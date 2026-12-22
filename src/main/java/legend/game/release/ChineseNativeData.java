package legend.game.release;

import legend.game.unpacker.ChineseDiscs;

import java.io.BufferedInputStream;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.FileVisitResult;
import java.nio.file.Files;
import java.nio.file.LinkOption;
import java.nio.file.Path;
import java.nio.file.SimpleFileVisitor;
import java.nio.file.attribute.BasicFileAttributes;
import java.util.HexFormat;
import java.util.Map;
import java.util.TreeMap;

import static legend.game.release.ReleaseFiles.require;

/**
 * Checks files extracted from the experimental Chinese discs against the tested extraction of the v1.0 translation. Starting the game
 * checks the name and size of every file. Setup and Verify also check the contents. Converted audio only has to be undamaged, because
 * some computers convert it slightly differently.
 */
final class ChineseNativeData {
  private ChineseNativeData() { }

  private static final int FILES = 113_406;
  private static final String NAMES_AND_SIZES_SHA = "6c9fd6c1a9006f51f7a0cf5ac3c0be7c574a5ec37251dce8d28d8ab563cdc8da";
  private static final String CONTENTS_SHA = "bac76369744fff0fcda898f5ff6bedce9bb37f71e4092ca2c2670627e72b5155";
  private static final String EXECUTABLE_SHA = "b6873cd146d1385d36af67374468572205f535ac97bf9325f3f369a9f46defd6";
  private static final String COMBAT_SCRIPT_SHA = "0f24cd26638b67e658c206ed49bc9f8cc52f87197b021f427fcd9fb0c6fb836b";
  private static final String AGAIN = " To fix this, run Uninstall (your saves are kept), delete the extracted data folder, then run Setup with your four v1.0 Chinese discs.";

  static void sentinels(final Path root) throws IOException {
    final Path marker = root.resolve(ChineseDiscs.MARKER);
    require(Files.isRegularFile(marker, LinkOption.NOFOLLOW_LINKS) && Files.readString(marker).strip().equals(ChineseDiscs.MARKER_VALUE),
        "Select a files directory extracted from the Chinese discs: " + root);
    final Path version = root.resolve("version");
    require(Files.isRegularFile(version, LinkOption.NOFOLLOW_LINKS) && Files.readString(version).strip().equals("5"), "The extracted files in " + root + " are out of date." + AGAIN);
    ReleaseFiles.verifiedMember(root, RetailNativeProfile.DART, RetailNativeProfile.DART_SHA);
    ReleaseFiles.verifiedMember(root, "player_combat_script", COMBAT_SCRIPT_SHA);
    for(final String name : ChineseDiscs.EXECUTABLES) {
      ReleaseFiles.verifiedMember(root, name, EXECUTABLE_SHA);
    }
  }

  static RetailNativeProfile.Result verify(final Path root, final boolean contents) throws IOException {
    final long start = System.nanoTime();
    sentinels(root);
    final Map<String, Long> sizes = new TreeMap<>();
    Files.walkFileTree(root, new SimpleFileVisitor<>() {
      @Override
      public FileVisitResult preVisitDirectory(final Path directory, final BasicFileAttributes attrs) throws IOException {
        require(ReleaseFiles.ordinary(attrs), "Linked native-data directory: " + directory);
        return directory.equals(root.resolve("patches")) || directory.equals(root.resolve("tmp")) ? FileVisitResult.SKIP_SUBTREE : FileVisitResult.CONTINUE;
      }

      @Override
      public FileVisitResult visitFile(final Path file, final BasicFileAttributes attrs) throws IOException {
        require(ReleaseFiles.ordinary(attrs) && attrs.isRegularFile(), "Linked or non-regular native-data entry: " + file);
        if(!file.getFileName().toString().equals("version") && !file.getFileName().toString().equals(".gitignore")) {
          sizes.put(root.relativize(file).toString().replace('\\', '/'), attrs.size());
        }
        return FileVisitResult.CONTINUE;
      }
    });
    require(sizes.size() == FILES, "Expected " + FILES + " extracted files, found " + sizes.size() + "." + AGAIN);

    final var namesAndSizes = ReleaseFiles.digest();
    final var tree = ReleaseFiles.digest();
    long bytes = 0;
    for(final var entry : sizes.entrySet()) {
      final String name = entry.getKey();
      final boolean audio = name.endsWith(".opus");
      namesAndSizes.update((name + '\t' + (audio ? "audio" : entry.getValue()) + '\n').getBytes(StandardCharsets.UTF_8));
      bytes += entry.getValue();

      if(contents) {
        final Path file = ReleaseFiles.member(root, name);
        tree.update((name + '\t' + (audio ? "audio" : ReleaseFiles.sha256(file)) + '\n').getBytes(StandardCharsets.UTF_8));
      }

      if(audio) {
        verifyAudio(root.resolve(name), name);
      }
    }

    check(namesAndSizes.digest(), NAMES_AND_SIZES_SHA, "names and sizes");
    if(contents) {
      check(tree.digest(), CONTENTS_SHA, "contents");
    }
    return new RetailNativeProfile.Result(ChineseDiscs.MARKER_VALUE, sizes.size(), bytes, (System.nanoTime() - start) / 1_000_000, 0);
  }

  private static void verifyAudio(final Path file, final String name) throws IOException {
    try(final var input = new BufferedInputStream(Files.newInputStream(file, LinkOption.NOFOLLOW_LINKS))) {
      RetailNativeProfile.oggIdentity(input, RetailNativeProfile.ANY_PAGES);
    } catch(final IOException e) {
      throw new IOException(name + " is damaged (" + e.getMessage() + ")." + AGAIN, e);
    }
  }

  private static void check(final byte[] digest, final String expected, final String what) throws IOException {
    final String actual = HexFormat.of().formatHex(digest);
    require(actual.equals(expected), "The extracted files don't match the tested v1.0 Chinese discs (" + what + ' ' + actual + ")." + AGAIN);
  }
}
