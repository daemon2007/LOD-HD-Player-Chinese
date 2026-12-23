package legend.core.font;

import it.unimi.dsi.fastutil.chars.Char2ObjectMap;
import it.unimi.dsi.fastutil.chars.Char2ObjectOpenHashMap;
import legend.core.gte.MV;
import legend.core.lang.I18nText;
import legend.core.renderer.QueuedModelStandard;
import legend.core.renderer.Texture;
import legend.core.renderer.Translucency;
import legend.game.unpacker.ChineseDiscs;
import org.apache.logging.log4j.LogManager;
import org.apache.logging.log4j.Logger;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Path;

/**
 * Smooth characters for the Chinese discs and menus, from an image made by tools/lang/chinese_font.py. They take up the same space on
 * screen as the characters of the disc font, which is used instead if the image can't be loaded.
 */
class ChineseFont extends Font {
  private static final Logger LOGGER = LogManager.getFormatterLogger(ChineseFont.class);

  static final String IMAGE = "/chinese/font.png";
  // Same as in chinese_font.py
  static final int COLUMNS = 56;
  static final int SIZE = 64;
  static final int SPACING = 72;
  static final int IMAGE_WIDTH = COLUMNS * SPACING;
  static final int IMAGE_HEIGHT = Math.ceilDiv(ChineseDiscs.ROWS * ChineseDiscs.COLUMNS, COLUMNS) * SPACING;

  private final Font discFont;
  private boolean failed;

  /** @param characters see {@link ChineseDiscs#characters()} */
  ChineseFont(final char[] characters, final Font discFont) {
    super(Path.of("chinese-font.png"), new I18nText("lod_core.font.invalid.name"), glyphs(characters));
    this.discFont = discFont;
  }

  static Char2ObjectMap<Glyph> glyphs(final char[] characters) {
    final Char2ObjectMap<Glyph> glyphs = new Char2ObjectOpenHashMap<>();

    for(int i = 0; i < ChineseDiscs.ROWS * ChineseDiscs.COLUMNS; i++) {
      final char character = characters[ChineseDiscs.code(i)];

      if(character != ChineseDiscs.NO_CHARACTER) {
        final int u = i % COLUMNS * SPACING;
        final int v = i / COLUMNS * SPACING;

        // Text from the discs uses private codes, the menus use Unicode
        FontManager.addChineseGlyph(glyphs, (char)(ChineseDiscs.FIRST_CHAR + i), u, v, SIZE);
        FontManager.addChineseGlyph(glyphs, character, u, v, SIZE);
      }
    }

    return glyphs;
  }

  static byte[] image() throws IOException {
    try(final InputStream stream = ChineseFont.class.getResourceAsStream(IMAGE)) {
      if(stream == null) {
        throw new IOException(IMAGE + " is missing");
      }

      return stream.readAllBytes();
    }
  }

  @Override
  protected Texture loadTexture(final String textureName, final String fontName) {
    final Texture texture;
    try {
      texture = Texture.filteredPngBytes(textureName, image());
    } catch(final IOException e) {
      throw new RuntimeException(e);
    }

    if(texture.width != IMAGE_WIDTH || texture.height != IMAGE_HEIGHT) {
      texture.delete();
      throw new RuntimeException(IMAGE + " has the wrong size");
    }

    texture.generateMipmaps();
    return texture;
  }

  @Override
  public void init() {
    if(!this.failed) {
      try {
        super.init();
        return;
      } catch(final RuntimeException e) {
        LOGGER.error("Failed to load the Chinese font, using the one from the discs", e);
        this.failed = true;
      }
    }

    this.discFont.init();
  }

  @Override
  public QueuedModelStandard queueChar(final char chr, final MV transforms) {
    if(this.failed) {
      return this.discFont.queueChar(chr, transforms);
    }

    return smooth(super.queueChar(chr, transforms));
  }

  /**
   * Blends the edges with what's behind them. Callers can still set another translucency or alpha. The alpha has to be set for the
   * edges to stay smooth with {@link Translucency#B_PLUS_F}.
   */
  static QueuedModelStandard smooth(final QueuedModelStandard model) {
    return model.translucency(Translucency.HALF_B_PLUS_HALF_F).alpha(1.0f).useTextureAlpha();
  }
}
