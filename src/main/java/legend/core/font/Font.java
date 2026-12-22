package legend.core.font;

import it.unimi.dsi.fastutil.chars.Char2ObjectMap;
import legend.core.gpu.Bpp;
import legend.core.gte.MV;
import legend.core.lang.TextComponent;
import legend.core.memory.Method;
import legend.core.renderer.Obj;
import legend.core.renderer.QuadBuilder;
import legend.core.renderer.QueuedModelStandard;
import legend.core.renderer.Texture;

import javax.annotation.Nullable;
import java.nio.file.Path;

import static legend.core.GameEngine.RENDERER;

public class Font {
  public final Path path;
  public final TextComponent name;
  private final Char2ObjectMap<Glyph> glyphs;
  /** Draws characters this font doesn't have. Only used with the Chinese discs. */
  @Nullable
  private Font fallback;

  private Texture texture;
  private Obj obj;

  public Font(final Path path, final TextComponent name, final Char2ObjectMap<Glyph> glyphs) {
    this.path = path;
    this.name = name;
    this.glyphs = glyphs;
  }

  Font fallback(final Font fallback) {
    this.fallback = fallback;
    return this;
  }

  @Nullable
  private Glyph glyph(final char chr) {
    final Glyph glyph = this.glyphs.get(chr);
    return glyph != null || this.fallback == null ? glyph : this.fallback.glyphs.get(chr);
  }

  protected Path imagePath(final String fontName) {
    return this.path.resolveSibling(fontName.substring(0, fontName.lastIndexOf('.')) + ".png");
  }

  public void init() {
    if(this.texture == null) {
      final String fontName = this.path.getFileName().toString();
      this.texture = Texture.png("Font " + fontName, this.imagePath(fontName));
      this.texture.persistent = true;
    }

    if(this.obj == null) {
      final QuadBuilder builder = new QuadBuilder("Font " + this.name);

      for(final Glyph glyph : this.glyphs.values()) {
        glyph.index = builder.currentQuadIndex();

        builder
          .add()
          .bpp(Bpp.BITS_24)
          .uv(glyph.texU / (float)this.texture.width, glyph.texV / (float)this.texture.height)
          .uvSize(glyph.texW / (float)this.texture.width, glyph.texH / (float)this.texture.height)
          .pos(glyph.x, glyph.y, 0.0f)
          .posSize(glyph.w, glyph.h)
        ;
      }

      this.obj = builder.build();
      this.obj.persistent = true;
    }
  }

  public QueuedModelStandard queueChar(final char chr, final MV transforms) {
    if(this.fallback != null && !this.glyphs.containsKey(chr) && this.fallback.glyphs.containsKey(chr)) {
      this.fallback.init();
      return this.fallback.queueChar(chr, transforms);
    }

    final Glyph glyph = this.glyphs.get(chr);

    if(glyph == null) {
      final MV mv = new MV(transforms);
      mv.scale(5.0f, 5.0f, 1.0f);
      mv.transfer.x += 5.0f;
      mv.transfer.y += 5.0f;
      return RENDERER.queueOrthoModel(RENDERER.lineBox, mv, QueuedModelStandard.class);
    }

    return RENDERER.queueOrthoModel(this.obj, transforms, QueuedModelStandard.class)
      .texture(this.texture)
      .vertices(this.glyphs.get(chr).index * 4, 4)
    ;
  }

  public boolean usesColour(final char chr) {
    final Glyph glyph = this.glyph(chr);
    return glyph != null && glyph.colour;
  }

  public int charWidth(final char chr) {
    final Glyph glyph = this.glyph(chr);
    return glyph == null ? 8 : glyph.w;
  }

  /** Measures the width of a single line (up to the first linebreak encountered) */
  public int lineWidth(final String text) {
    return this.lineWidth(text, 0);
  }

  /** Measures the width of a single line (up to the first linebreak encountered) */
  public int lineWidth(final String text, final int start) {
    int width = 0;
    for(int index = start; index < text.length(); index++) {
      final char c = text.charAt(index);

      if(c == '\n') {
        break;
      }

      final Glyph glyph = this.glyph(c);

      if(glyph != null) {
        width += glyph.w;
      }
    }

    return width;
  }

  /** Measures the width of the whole string, taking linebreaks into account. The width will be the width of the widest line. */
  @Method(0x8002a59cL)
  public int textWidth(final String text) {
    int width = 0;
    int currentWidth = 0;
    for(int index = 0; index < text.length(); index++) {
      if(text.charAt(index) == '\n') {
        currentWidth = 0;
      }

      currentWidth += this.charWidth(text.charAt(index));

      if(currentWidth > width) {
        width = currentWidth;
      }
    }

    return width;
  }

  public int textHeight(final String text) {
    int lines = 1;
    int newlinePos = -1;
    while((newlinePos = text.indexOf('\n', newlinePos + 1)) != -1) {
      lines++;
    }

    return lines * 12;
  }
}
