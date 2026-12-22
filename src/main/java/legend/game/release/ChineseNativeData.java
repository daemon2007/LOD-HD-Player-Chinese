package legend.game.release;

import legend.game.unpacker.ChineseDiscs;

import java.io.IOException;
import java.nio.file.FileVisitResult;
import java.nio.file.Files;
import java.nio.file.LinkOption;
import java.nio.file.Path;
import java.nio.file.SimpleFileVisitor;
import java.nio.file.attribute.BasicFileAttributes;

import static legend.game.release.ReleaseFiles.require;

/**
 * Loose check of files extracted from the experimental Chinese discs. There is no qualified reference copy to compare against, so
 * this only proves that extraction finished and that the files the engine and HD Dart depend on are the expected ones. Every HD model
 * still checks its own original before it replaces anything.
 */
final class ChineseNativeData {
  private ChineseNativeData() { }

  private static final int MINIMUM_FILES = 100_000;
  private static final String COMBAT_SCRIPT_SHA = "0f24cd26638b67e658c206ed49bc9f8cc52f87197b021f427fcd9fb0c6fb836b";

  static void sentinels(final Path root) throws IOException {
    final Path marker = root.resolve(ChineseDiscs.MARKER);
    require(Files.isRegularFile(marker, LinkOption.NOFOLLOW_LINKS) && Files.readString(marker).strip().equals(ChineseDiscs.MARKER_VALUE),
        "Select a files directory extracted from the Chinese discs: " + root);
    require(Files.readString(root.resolve("version")).strip().equals("5"), "Extract the Chinese discs again: " + root);
    ReleaseFiles.verifiedMember(root, RetailNativeProfile.DART, RetailNativeProfile.DART_SHA);
    ReleaseFiles.verifiedMember(root, "player_combat_script", COMBAT_SCRIPT_SHA);
    for(final String name : ChineseDiscs.EXECUTABLES) {
      require(Files.isRegularFile(root.resolve(name), LinkOption.NOFOLLOW_LINKS), "Missing " + name + ". Extract the Chinese discs again.");
    }
    for(final String name : new String[]{"encounters", "shadow.ctmd", "shadow.anim", "shadow.tim", "font.tim", "throw_item", ChineseDiscs.FONT}) {
      require(Files.isRegularFile(root.resolve(name), LinkOption.NOFOLLOW_LINKS), "Missing " + name + ". Extract the Chinese discs again.");
    }
  }

  static RetailNativeProfile.Result verify(final Path root) throws IOException {
    final long start = System.nanoTime();
    sentinels(root);
    final long[] totals = new long[2];
    Files.walkFileTree(root, new SimpleFileVisitor<>() {
      @Override
      public FileVisitResult preVisitDirectory(final Path directory, final BasicFileAttributes attrs) throws IOException {
        require(ReleaseFiles.ordinary(attrs), "Linked native-data directory: " + directory);
        return directory.equals(root.resolve("patches")) || directory.equals(root.resolve("tmp")) ? FileVisitResult.SKIP_SUBTREE : FileVisitResult.CONTINUE;
      }

      @Override
      public FileVisitResult visitFile(final Path file, final BasicFileAttributes attrs) throws IOException {
        require(ReleaseFiles.ordinary(attrs), "Linked native-data entry: " + file);
        totals[0]++;
        totals[1] += attrs.size();
        return FileVisitResult.CONTINUE;
      }
    });
    require(totals[0] >= MINIMUM_FILES, "Expected at least " + MINIMUM_FILES + " extracted files, found " + totals[0] + ". Extract the Chinese discs again.");
    return new RetailNativeProfile.Result(ChineseDiscs.MARKER_VALUE, (int)totals[0], totals[1], (System.nanoTime() - start) / 1_000_000, 0);
  }
}
