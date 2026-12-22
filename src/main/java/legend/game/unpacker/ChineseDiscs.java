package legend.game.unpacker;

import org.apache.logging.log4j.LogManager;
import org.apache.logging.log4j.Logger;

import javax.imageio.ImageIO;
import java.awt.image.BufferedImage;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Arrays;
import java.util.List;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;

/**
 * Experimental support for the Simplified Chinese fan translation of the Japanese release (SCPS-10119 to SCPS-10122).
 * Everything here is inactive unless the game is started with {@code -Dlod.discs=chinese}.
 */
public final class ChineseDiscs {
  private ChineseDiscs() { }

  private static final Logger LOGGER = LogManager.getFormatterLogger(ChineseDiscs.class);

  private static final boolean ENABLED = "chinese".equals(System.getProperty("lod.discs"));

  static final String[] DISK_IDS = {"SCPS10119", "SCPS10120", "SCPS10121", "SCPS10122"};
  public static final List<String> EXECUTABLES = List.of("SCPS_101.19", "SCPS_101.20", "SCPS_101.21", "SCPS_101.22");

  /** Written to the extracted files so that a US and a Chinese extraction can't be mistaken for each other */
  public static final String MARKER = "disc-region";
  public static final String MARKER_VALUE = "scps-10119-zh-v1";
  public static final String FONT = "disc-font.png";

  // Self-extracting binaries
  private static final int STUB_FIRST_OP = 0x00a0_6821;
  private static final int OVERLAY_DATA = 0x1b8;
  /** The one data file that's packed like the overlays */
  private static final String MENU_LAYOUT = "SECT/DRGN0.BIN/6666";
  /** One entry near the start of the menu layout has two more pieces than in the US version, moving everything after it */
  private static final int MENU_LAYOUT_SHIFT = 0x28;
  private static final int EXECUTABLE_DATA = 0x9b8;

  // Text. Each font sheet holds four one-bit planes of 12x12 characters. Codes advance 32 per row but only 21 are used.
  private static final int CELL = 12;
  /** Characters are spaced 14 pixels apart in both directions, on screen and in the image we write */
  public static final int SPACING = 14;
  public static final int COLUMNS = 21;
  private static final int CODES_PER_ROW = 32;
  /** 0x1000 / 32 */
  public static final int ROWS = 128;
  private static final int LAST_CODE = ROWS * CODES_PER_ROW;
  /** Clear of the button icons (e000-e309) and textbox input actions (ef00-efff) */
  public static final char FIRST_CHAR = '\ue400';
  /** Never has a glyph, so it draws as an empty box */
  private static final char UNKNOWN = '\ue3ff';
  /** Text that comes from the engine rather than the discs (digits, names) keeps its US codes, moved out of the way of the disc's codes */
  private static final int ENGINE_TEXT = 0x9000;

  /** In place of a character for codes that have none */
  public static final char NO_CHARACTER = '\ufffd';

  private static final Set<Integer> reported = ConcurrentHashMap.newKeySet();

  public static boolean enabled() {
    return ENABLED;
  }

  // Unpacking

  static boolean packedOverlayDiscriminator(final PathNode node, final Set<String> flags) {
    return ENABLED && (node.fullPath.startsWith("OVL/") && node.fullPath.endsWith(".OV_") || MENU_LAYOUT.equals(node.fullPath)) && node.data.size() > OVERLAY_DATA && node.data.readInt(0) == STUB_FIRST_OP;
  }

  static void packedOverlayTransformer(final PathNode node, final Transformations transformations, final Set<String> flags) {
    transformations.replaceNode(node, new FileData(decompress(bytes(node.data), OVERLAY_DATA)));
  }

  static boolean executableDiscriminator(final PathNode node, final Set<String> flags) {
    return ENABLED && EXECUTABLES.getFirst().equals(node.fullPath) && !flags.contains(node.fullPath);
  }

  static void executableTransformer(final PathNode node, final Transformations transformations, final Set<String> flags) {
    flags.add(node.fullPath);
    transformations.addNode(node);
    transformations.addNode("lod_engine", new FileData(decompress(bytes(node.data), EXECUTABLE_DATA)));
  }

  /** The unpacked main program, which has some of the menu text */
  public static FileData engine(final Path root) throws IOException {
    return new FileData(decompress(Files.readAllBytes(root.resolve(EXECUTABLES.getFirst())), EXECUTABLE_DATA));
  }

  /** The Japanese DRGN1 lacks the US version's empty first file, so every file is numbered one lower */
  static int fileOffset(final PathNode archive, final int count) {
    return ENABLED && "SECT/DRGN1.BIN".equals(archive.fullPath) && count == 402 ? 1 : 0;
  }

  /** Converts an offset into the US menu layout file (past its first few entries) */
  public static int menuLayoutOffset(final int offset) {
    return ENABLED ? offset + MENU_LAYOUT_SHIFT : offset;
  }

  /** Puts the title screen images in the US order. The logo is in pieces, but the engine has its own. There's no copyright line. */
  public static List<FileData> titleImages(final List<FileData> files) {
    if(!ENABLED) {
      return files;
    }

    final FileData blank = emptyFontTim();
    return List.of(files.get(11), files.get(12), files.get(10), files.get(9), files.get(13), blank, blank, files.get(1), files.get(2), files.get(3), files.get(4));
  }

  /** Leaves out the extra font sheets */
  public static List<FileData> basicUiImages(final List<FileData> files) {
    return ENABLED ? List.of(files.get(0), files.get(11), files.get(12), files.get(13), files.get(14)) : files;
  }

  /** The engine never displays the retail font, but expects the file. 64x56 4bpp image with a 32x1 palette. */
  static FileData emptyFontTim() {
    final int clutSize = 0xc + 32 * 2;
    final int imageSize = 0xc + 16 * 56 * 2;
    final FileData tim = new FileData(new byte[0x8 + clutSize + imageSize]);
    tim.writeInt(0x0, 0x10);
    tim.writeInt(0x4, 0x8);
    tim.writeInt(0x8, clutSize);
    tim.writeShort(0x10, 32);
    tim.writeShort(0x12, 1);
    tim.writeInt(0x8 + clutSize, imageSize);
    tim.writeShort(0x8 + clutSize + 0x8, 16);
    tim.writeShort(0x8 + clutSize + 0xa, 56);
    return tim;
  }

  private static byte[] bytes(final FileData data) {
    final byte[] out = new byte[data.size()];
    data.read(0, out, 0, out.length);
    return out;
  }

  /**
   * LZ with single-bit flags, most significant bit first. 1: literal. 01: long match (13-bit distance, 3-bit length, or an extra
   * length byte where 0 ends the stream). 00: short match (2-bit length, 8-bit distance). References before the start read as 0.
   */
  static byte[] decompress(final byte[] in, final int start) {
    byte[] out = new byte[in.length * 4];
    int size = 0;
    int pos = start;
    int flags = 0;
    int remaining = 0;

    while(true) {
      int code = 0;
      int needed = 1;
      int read = 0;

      // Up to four flag bits make up one operation: 1 | 01 | 00xx
      while(read < needed) {
        if(remaining == 0) {
          flags = in[pos++] & 0xff;
          remaining = 8;
        }

        remaining--;
        code = code << 1 | flags >>> remaining & 0x1;
        read++;

        if(read == 1 && code == 0) {
          needed = 2;
        } else if(read == 2 && code == 0) {
          needed = 4;
        }
      }

      final int distance;
      final int length;
      if(read == 1) {
        distance = 0;
        length = 1;
      } else if(read == 2) {
        final int value = (in[pos] & 0xff) << 8 | in[pos + 1] & 0xff;
        pos += 2;
        distance = 0x2000 - (value >>> 3);

        if((value & 0x7) != 0) {
          length = (value & 0x7) + 2;
        } else {
          final int extra = in[pos++] & 0xff;

          if(extra == 0) {
            return Arrays.copyOf(out, size);
          }

          length = extra + 1;
        }
      } else {
        distance = 0x100 - (in[pos++] & 0xff);
        length = code + 2;
      }

      if(size + length > out.length) {
        out = Arrays.copyOf(out, out.length * 2);
      }

      if(distance == 0) {
        out[size++] = in[pos++];
      } else {
        for(int i = 0; i < length; i++) {
          final int src = size - distance;
          out[size++] = src < 0 ? 0 : out[src];
        }
      }
    }
  }

  /** Runs once all files are on disk */
  static void finish(final Path root) throws IOException {
    writeFont(root.resolve("SECT/DRGN0.BIN/6669"), root.resolve(FONT));
    Files.writeString(root.resolve(MARKER), MARKER_VALUE);
  }

  private static void writeFont(final Path sheets, final Path output) throws IOException {
    final FileData[] tims = new FileData[12];
    for(int i = 0; i < tims.length; i++) {
      tims[i] = new FileData(Files.readAllBytes(sheets.resolve(Integer.toString(i))));
    }

    final BufferedImage image = new BufferedImage(COLUMNS * SPACING, ROWS * SPACING, BufferedImage.TYPE_INT_ARGB);
    int used = 0;

    for(int code = 0; code < LAST_CODE; code++) {
      final int column = code % CODES_PER_ROW;
      if(column >= COLUMNS) {
        continue;
      }

      final int sheet;
      final int row;
      if(code < 0x680) {
        sheet = 0;
        row = code >>> 7;
      } else if(code < 0xb80) {
        sheet = 1 + (code - 0x680 >>> 7);
        row = 0;
      } else {
        sheet = 11;
        row = code - 0xb80 >>> 7;
      }
      // The ranges start on multiples of 128, so the plane doesn't depend on which one the code is in
      final int plane = code >>> 5 & 0x3;

      boolean drawn = false;
      for(int y = 0; y < CELL; y++) {
        for(int x = 0; x < CELL; x++) {
          if((texel(tims[sheet], column * CELL + x, row * CELL + y) >>> plane & 0x1) != 0) {
            image.setRGB(column * SPACING + x, code / CODES_PER_ROW * SPACING + y, 0xffff_ffff);
            drawn = true;
          }
        }
      }

      if(drawn) {
        used++;
      }
    }

    if(used < 2000) {
      throw new UnpackerException("Only " + used + " characters found in the disc font. These may not be the supported Chinese discs.");
    }

    ImageIO.write(image, "png", output.toFile());
    LOGGER.info("Disc font written with %d characters", used);
  }

  /** 4bpp TIM */
  private static int texel(final FileData tim, final int x, final int y) {
    final int block = (tim.readInt(0x4) & 0x8) == 0 ? 0x8 : 0x8 + tim.readInt(0x8);
    final int stride = tim.readUShort(block + 0x8) * 2;

    if(x >= stride * 2 || y >= tim.readUShort(block + 0xa)) {
      return 0;
    }

    return tim.readUByte(block + 0xc + y * stride + x / 2) >>> (x & 0x1) * 4 & 0xf;
  }

  // Text

  /** @return the US code to look up for engine text and control codes, or -1 if the code is a character on the discs */
  public static int usCode(final int code) {
    if(code >= 0xa000) {
      return code;
    }

    return code >= ENGINE_TEXT ? code - ENGINE_TEXT : -1;
  }

  public static int engineTextCode(final int usCode) {
    return usCode < ENGINE_TEXT ? usCode + ENGINE_TEXT : usCode;
  }

  /** The code of the nth character cell in the font image */
  public static int code(final int cell) {
    return cell / COLUMNS * CODES_PER_ROW + cell % COLUMNS;
  }

  /** The character that each code on the discs stands for */
  public static char[] characters() throws IOException {
    final char[] characters = new char[LAST_CODE];
    Arrays.fill(characters, NO_CHARACTER);

    try(final BufferedReader reader = new BufferedReader(new InputStreamReader(ChineseDiscs.class.getResourceAsStream("/chinese/characters.txt"), StandardCharsets.UTF_8))) {
      for(int row = 0; row < ROWS; row++) {
        final String line = reader.readLine();

        if(line == null || line.length() != COLUMNS) {
          throw new IOException("Bad character table row " + row);
        }

        line.getChars(0, COLUMNS, characters, row * CODES_PER_ROW);
      }
    }

    return characters;
  }

  public static char toChar(final int code) {
    if(code >= LAST_CODE || code % CODES_PER_ROW >= COLUMNS) {
      if(reported.add(code)) {
        LOGGER.warn("Character code %x is not in the disc font", code);
      }

      return UNKNOWN;
    }

    return (char)(FIRST_CHAR + code / CODES_PER_ROW * COLUMNS + code % CODES_PER_ROW);
  }
}
