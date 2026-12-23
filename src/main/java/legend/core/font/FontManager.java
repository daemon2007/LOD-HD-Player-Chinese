package legend.core.font;

import it.unimi.dsi.fastutil.chars.Char2ObjectMap;
import it.unimi.dsi.fastutil.chars.Char2ObjectMaps;
import it.unimi.dsi.fastutil.chars.Char2ObjectOpenHashMap;
import legend.core.lang.I18nText;
import legend.game.unpacker.ChineseDiscs;
import legend.game.unpacker.DevelopmentAssetSource;
import org.apache.logging.log4j.LogManager;
import org.apache.logging.log4j.Logger;
import org.json.JSONObject;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.HashMap;
import java.util.Map;

public class FontManager {
  private static final Logger LOGGER = LogManager.getFormatterLogger(FontManager.class);

  private final Font INVALID = new Font(null, new I18nText("lod_core.font.invalid.name"), Char2ObjectMaps.emptyMap());

  private Font discFont;
  private Font chineseFont;

  private final Map<Path, Font> fonts = new HashMap<>();

  public Font get(Path path) {
    path = path.normalize();

    if(this.fonts.containsKey(path)) {
      return this.fonts.get(path);
    }

    LOGGER.info("Loading font %s", path);

    try {
      final JSONObject file = new JSONObject(Files.readString(path));

      final String name = file.getString("name");
      final JSONObject jsonGlyphs = file.getJSONObject("glyphs");

      final Char2ObjectMap<Glyph> glyphs = new Char2ObjectOpenHashMap<>();
      final Font font = new Font(path, new I18nText(name), glyphs);

      for(final String key : jsonGlyphs.keySet()) {
        final char chr;
        if(key.length() == 1) {
          chr = key.charAt(0);
        } else {
          try {
            chr = (char)Integer.parseUnsignedInt(key.substring(2), 16);
          } catch(final Throwable e) {
            LOGGER.error("Failed to parse glyph code %s in font %s", key, path);
            continue;
          }
        }

        final JSONObject glyph = jsonGlyphs.getJSONObject(key);
        final int texU = glyph.getInt("texU");
        final int texV = glyph.getInt("texV");
        final int texW = glyph.getInt("texW");
        final int texH = glyph.getInt("texH");
        final int x = glyph.getInt("x");
        final int y = glyph.getInt("y");
        final int w = glyph.getInt("w");
        final int h = glyph.getInt("h");
        final boolean colour = glyph.getBoolean("colour");

        glyphs.put(chr, new Glyph(chr, texU, texV, texW, texH, x, y, w, h, colour));
      }

      if(ChineseDiscs.enabled()) {
        // The disc font is only used for characters that ours doesn't have
        final Font chineseFont = this.chineseFont();
        if(chineseFont != null) {
          font.addMissing(chineseFont);
        }
        font.addMissing(this.discFont());
      }

      this.fonts.put(path, font);
      return font;
    } catch(final Throwable e) {
      LOGGER.error("Failed to load font %s", path);
      LOGGER.error("", e);
    }

    return this.INVALID;
  }

  private Font chineseFont() {
    if(this.chineseFont == null) {
      try {
        this.chineseFont = new ChineseFont(ChineseDiscs.characters(), this.discFont());
      } catch(final IOException e) {
        LOGGER.error("Failed to load the Chinese character table", e);
      }
    }

    return this.chineseFont;
  }

  /** The image is only read when a character is first drawn, since the location of the unpacked files isn't known yet */
  Font discFont() {
    if(this.discFont == null) {
      final Char2ObjectMap<Glyph> glyphs = new Char2ObjectOpenHashMap<>();
      final int spacing = ChineseDiscs.SPACING;

      char[] characters = {};
      try {
        characters = ChineseDiscs.characters();
      } catch(final IOException e) {
        LOGGER.error("Failed to load the Chinese character table", e);
      }

      for(int i = 0; i < ChineseDiscs.ROWS * ChineseDiscs.COLUMNS; i++) {
        final int u = i % ChineseDiscs.COLUMNS * spacing;
        final int v = i / ChineseDiscs.COLUMNS * spacing;

        // Text from the discs uses private codes, the menus use Unicode
        final char chr = (char)(ChineseDiscs.FIRST_CHAR + i);
        addChineseGlyph(glyphs, chr, u, v, spacing - 1);

        final int code = ChineseDiscs.code(i);
        if(code < characters.length && characters[code] != ChineseDiscs.NO_CHARACTER) {
          addChineseGlyph(glyphs, characters[code], u, v, spacing - 1);
        }
      }

      this.discFont = new Font(Path.of(ChineseDiscs.FONT), new I18nText("lod_core.font.invalid.name"), glyphs) {
        @Override
        protected Path imagePath(final String fontName) {
          return DevelopmentAssetSource.root().resolve(fontName);
        }
      };
    }

    return this.discFont;
  }

  /** Every Chinese character takes up the same space, whatever its size in the image */
  static void addChineseGlyph(final Char2ObjectMap<Glyph> glyphs, final char chr, final int u, final int v, final int imageSize) {
    final int size = ChineseDiscs.SPACING - 1;
    // The text renderer adds a pixel between characters, and expects them to start a pixel lower than they look
    glyphs.put(chr, new Glyph(chr, u, v, imageSize, imageSize, 0, 1, size, size, true));
  }
}
