package legend.game.i18n;

import legend.game.unpacker.ChineseDiscs;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Properties;
import java.util.Set;
import java.util.regex.Pattern;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

/** Uses only the committed resources, no disc data */
class ChineseMenusTest {
  private static final Pattern FORMAT_CODE = Pattern.compile("%(?:%|[-#+ 0,(]*\\d*(?:\\.\\d+)?[a-zA-Z])");

  private static Properties lang(final BufferedReader reader) throws IOException {
    final Properties out = new Properties();
    try(reader) {
      out.load(reader);
    }
    return out;
  }

  private static BufferedReader resource(final String name) {
    return new BufferedReader(new InputStreamReader(ChineseMenusTest.class.getResourceAsStream(name), StandardCharsets.UTF_8));
  }

  private static Properties english() throws IOException {
    final Properties out = new Properties();
    for(final String mod : List.of("lod", "lod_core", "turn_order")) {
      out.putAll(lang(resource("/" + mod + "/lang/en.lang")));
    }
    out.putAll(lang(Files.newBufferedReader(Path.of("lang", "unpacker.en.lang"))));
    return out;
  }

  private static List<String[]> rows(final String name) throws IOException {
    try(final BufferedReader reader = resource(name)) {
      return new ArrayList<>(reader.lines().filter(line -> !line.startsWith("#")).map(line -> line.split("\t")).toList());
    }
  }

  @Test
  void everyMenuTextIsCoveredOnce() throws IOException {
    final Properties own = lang(resource("/chinese/menus.lang"));
    final Set<String> keys = new HashSet<>(own.stringPropertyNames());
    for(final String[] row : rows("/chinese/disc-text.tsv")) {
      assertEquals(3, row.length, row[0]);
      assertTrue(keys.add(row[0]), "Listed twice: " + row[0]);
    }

    final Properties english = english();
    for(final String key : english.stringPropertyNames()) {
      assertTrue(keys.contains(key) || english.getProperty(key).isBlank(), "Not translated: " + key);
    }
    for(final String key : keys) {
      assertTrue(key.startsWith("text.") || key.startsWith("monster.") || english.containsKey(key), "Not in the English files: " + key);
    }
  }

  @Test
  void valuesInsertedIntoTextAreKept() throws IOException {
    final Properties english = english();
    final Properties own = lang(resource("/chinese/menus.lang"));
    for(final String key : own.stringPropertyNames()) {
      if(english.containsKey(key)) {
        assertEquals(codes(english.getProperty(key)), codes(own.getProperty(key)), key);
      }
    }
  }

  private static List<String> codes(final String text) {
    return FORMAT_CODE.matcher(text).results().map(match -> match.group()).toList();
  }

  @Test
  void everyCharacterCanBeDrawn() throws IOException {
    final Set<Character> drawable = new HashSet<>();
    for(final char chr : ChineseDiscs.characters()) {
      drawable.add(chr);
    }
    for(char chr = ' '; chr < 0x7f; chr++) {
      drawable.add(chr);
    }
    drawable.add('\n');
    drawable.remove(ChineseDiscs.NO_CHARACTER);

    final Properties own = lang(resource("/chinese/menus.lang"));
    for(final String key : own.stringPropertyNames()) {
      for(final char chr : own.getProperty(key).toCharArray()) {
        assertTrue(drawable.contains(chr), "No character " + chr + " for " + key);
      }
    }
    for(final String[] correction : rows("/chinese/corrections.tsv")) {
      for(final char chr : correction[1].toCharArray()) {
        assertTrue(drawable.contains(chr), "No character " + chr + " for a correction");
      }
    }
  }

  @Test
  void wrapsWithoutSplittingNumbersOrStartingWithPunctuation() {
    final String eleven = "一二三四五六七八九十一";
    assertEquals(eleven, ChineseMenus.wrap(eleven));
    assertEquals(eleven + "\n二", ChineseMenus.wrap(eleven + "二"));
    assertEquals("一二三四五六七八九十\n一。二", ChineseMenus.wrap(eleven + "。二"));
    assertEquals("一二三四五六七八九十\n20%%", ChineseMenus.wrap("一二三四五六七八九十20%%"));
    assertEquals("一\n二", ChineseMenus.wrap("一\n二"));
  }

  @Test
  void unreadableDiscsStillGiveOurOwnTexts(@TempDir final Path empty) {
    final Map<String, String> menus = ChineseMenus.load(empty);
    assertTrue(menus.containsKey("lod_core.ui.save_game.saved"));
    assertFalse(menus.containsKey("monster.0"));
  }

  @Test
  void changesNothingWithoutTheChineseDiscs() {
    assertFalse(ChineseDiscs.enabled());
    assertTrue(ChineseMenus.menus().isEmpty());
    assertEquals("Seles", ChineseMenus.text("Seles"));
    assertEquals("Seles 3", ChineseMenus.saveName("Seles 3"));
    assertEquals("Mantis", ChineseMenus.monster(0, "Mantis"));
  }
}
