package legend.game.i18n;

import legend.game.unpacker.ChineseDiscs;
import legend.game.unpacker.DevelopmentAssetSource;
import legend.game.unpacker.FileData;
import org.apache.logging.log4j.LogManager;
import org.apache.logging.log4j.Logger;

import java.io.BufferedReader;
import java.io.FileNotFoundException;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Properties;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Simplified Chinese menus for the Chinese discs. Our own translations are in menus.lang. Names and descriptions that are on the discs
 * are read from the player's own unpacked files, so that no text from the discs has to be distributed. disc-text.tsv says where they are.
 * Everything here returns the English text unchanged unless the game is started with {@code -Dlod.discs=chinese}.
 */
public final class ChineseMenus {
  private ChineseMenus() { }

  private static final Logger LOGGER = LogManager.getFormatterLogger(ChineseMenus.class);

  private static final String RESOURCES = "/chinese/";
  private static final int STRING_END = 0xa0ff;
  private static final int LINE_BREAK = 0xa1ff;
  /** Longer than any text we read, only there to catch a wrong offset */
  private static final int MAX_LENGTH = 100;

  /** Width limit for descriptions of equipment, items, and goods. English ones are up to 140 pixels wide and three lines high. */
  static final int DESCRIPTION_WIDTH = 144;
  private static final int CHARACTER_WIDTH = ChineseDiscs.SPACING - 1;
  private static final int LATIN_WIDTH = 8;
  private static final Pattern WRAPPED = Pattern.compile("lod\\.(?:equipment|items|goods)\\.\\w+\\.description");
  private static final String NOT_AT_LINE_START = "，。、；：？！）』」·~+";
  private static final Pattern NUMBERED_SAVE = Pattern.compile("^(.+?)( \\d+)$");

  /** Widths of the title screen menu's words in title_menu.png, with the margins. Printed by tools/lang/title_menu_zh.py. */
  public static final int[] TITLE_MENU_WIDTHS = {211, 211, 119, 119, 211};
  /** Where the keys go after "convert memcard" and "update available", which are both this wide */
  public static final float TITLE_HOTKEY_X = 73.0f;

  private static Map<String, String> loaded;

  /** The texts to use in place of the English ones. Empty until the discs are unpacked, since the characters are drawn with the disc font. */
  public static synchronized Map<String, String> menus() {
    if(!ChineseDiscs.enabled()) {
      return Map.of();
    }

    if(loaded == null) {
      final Path root = DevelopmentAssetSource.root();

      if(!Files.isRegularFile(root.resolve(ChineseDiscs.FONT))) {
        return Map.of();
      }

      loaded = load(root);
    }

    return loaded;
  }

  /** The words of the title screen menu are a picture, laid out like gfx/ui/title_menu.png */
  public static byte[] titleMenu() throws IOException {
    return resource("title_menu.png");
  }

  static byte[] resource(final String name) throws IOException {
    try(final InputStream stream = ChineseMenus.class.getResourceAsStream(RESOURCES + name)) {
      if(stream == null) {
        throw new FileNotFoundException(RESOURCES + name);
      }

      return stream.readAllBytes();
    }
  }

  /** For English text that's written in the code. Pass it through here when it's displayed, not where it's stored or compared. */
  public static String text(final String english) {
    if(!ChineseDiscs.enabled() || english == null) {
      return english;
    }

    return menus().getOrDefault("text." + english.strip().replaceAll("\\s+", " "), english);
  }

  public static String monster(final int id, final String english) {
    return ChineseDiscs.enabled() ? menus().getOrDefault("monster." + id, english) : english;
  }

  /** Saves keep their English names on disk ("Seles 3"), so that they stay readable without the Chinese discs */
  public static String saveName(final String name) {
    if(!ChineseDiscs.enabled()) {
      return name;
    }

    final Matcher matcher = NUMBERED_SAVE.matcher(name);
    return matcher.matches() ? text(matcher.group(1)) + matcher.group(2) : text(name);
  }

  static Map<String, String> load(final Path root) {
    final Map<String, String> menus = new HashMap<>();

    try {
      readDiscText(root, menus);
    } catch(final IOException | RuntimeException e) {
      LOGGER.error("Failed to read menu text from the Chinese discs, names and descriptions will be in English", e);
      menus.clear();
    }

    final Properties own = new Properties();
    try(final BufferedReader reader = open("menus.lang")) {
      own.load(reader);
    } catch(final IOException e) {
      LOGGER.error("Failed to load Chinese menus", e);
    }
    own.forEach((key, value) -> menus.put((String)key, (String)value));

    menus.replaceAll((key, value) -> WRAPPED.matcher(key).matches() ? wrap(value) : value);
    LOGGER.info("Loaded %d Chinese menu texts", menus.size());
    return Map.copyOf(menus);
  }

  private static void readDiscText(final Path root, final Map<String, String> menus) throws IOException {
    final char[] characters = ChineseDiscs.characters();
    final List<String[]> corrections = table("corrections.tsv");
    final Map<String, FileData> files = new HashMap<>();

    for(final String[] row : table("disc-text.tsv")) {
      FileData file = files.get(row[1]);

      if(file == null) {
        file = "engine".equals(row[1]) ? ChineseDiscs.engine(root) : new FileData(Files.readAllBytes(root.resolve("OVL").resolve(row[1] + ".OV_")));
        files.put(row[1], file);
      }

      String text = decode(file, Integer.parseInt(row[2], 16), characters);
      for(final String[] correction : corrections) {
        text = text.replace(correction[0], correction[1]);
      }

      final boolean formatted = !row[0].startsWith("text.") && !row[0].startsWith("monster.");
      menus.put(row[0], formatted ? text.replace("%", "%%") : text);
    }
  }

  static String decode(final FileData file, final int start, final char[] characters) throws IOException {
    final StringBuilder out = new StringBuilder();

    for(int i = 0; i < MAX_LENGTH; i++) {
      final int code = file.readUShort(start + i * 2);

      if(code == STRING_END) {
        return out.toString().strip();
      }

      final char chr = code == LINE_BREAK ? '\n' : code < characters.length ? characters[code] : ' ';

      // The disc font only has wide letters and digits, but the default font's narrow ones fit better
      if(chr >= '０' && chr <= '９' || chr >= 'Ａ' && chr <= 'Ｚ' || chr >= 'ａ' && chr <= 'ｚ' || chr == '％' || chr == '＋') {
        out.append((char)(chr - 0xfee0));
      } else {
        out.append(chr == '\u3000' || chr == ChineseDiscs.NO_CHARACTER ? ' ' : chr);
      }
    }

    throw new IOException("No text at %x".formatted(start));
  }

  /** Chinese has no spaces to break at. Keeps numbers and Latin words whole, and punctuation off the start of a line. */
  static String wrap(final String text) {
    final StringBuilder out = new StringBuilder();
    int width = 0;

    for(int start = 0; start < text.length(); ) {
      int end = start + 1;
      while(text.charAt(start) != '\n' && end < text.length() && (latin(text.charAt(end - 1)) && latin(text.charAt(end)) || NOT_AT_LINE_START.indexOf(text.charAt(end)) != -1)) {
        end++;
      }

      int partWidth = 0;
      for(int i = start; i < end; i++) {
        // %% is drawn as one character
        if(text.charAt(i) != '%' || i == start || text.charAt(i - 1) != '%') {
          partWidth += latin(text.charAt(i)) ? LATIN_WIDTH : CHARACTER_WIDTH;
        }
      }

      if(text.charAt(start) == '\n') {
        width = 0;
        partWidth = 0;
      } else if(width != 0 && width + partWidth > DESCRIPTION_WIDTH) {
        out.append('\n');
        width = 0;
      }

      out.append(text, start, end);
      width += partWidth;
      start = end;
    }

    return out.toString();
  }

  private static boolean latin(final char chr) {
    return chr > ' ' && chr < 0x7f;
  }

  private static List<String[]> table(final String name) throws IOException {
    final List<String[]> rows = new ArrayList<>();

    try(final BufferedReader reader = open(name)) {
      for(String line = reader.readLine(); line != null; line = reader.readLine()) {
        if(!line.isEmpty() && line.charAt(0) != '#') {
          rows.add(line.split("\t"));
        }
      }
    }

    return rows;
  }

  private static BufferedReader open(final String name) throws IOException {
    final InputStream in = ChineseMenus.class.getResourceAsStream(RESOURCES + name);

    if(in == null) {
      throw new IOException("Missing " + RESOURCES + name);
    }

    return new BufferedReader(new InputStreamReader(in, StandardCharsets.UTF_8));
  }
}
