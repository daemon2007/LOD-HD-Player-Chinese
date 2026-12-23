package legend.game.unpacker.scripts;

import org.junit.jupiter.api.Test;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.util.stream.Stream;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

class RelocatingPatcherTest {
  private static List<String> apply(final String source, final String patch) throws IOException {
    return RelocatingPatcher.apply(source.lines().toList(), patch.lines().toList());
  }

  private static void refuses(final String source, final String patch) {
    assertThrows(IOException.class, () -> apply(source, patch));
  }

  @Test
  void movesTheChangeAndRenamesItsLabels() throws IOException {
    assertEquals(List.of("yield", "LABEL_7:", "mov 0x2, stor[1]", "gosub inl[:LABEL_7]", "return"),
        apply("yield\nLABEL_7:\nmov 0x1, stor[1]\nreturn", "@@ -1,3 +1,4 @@\n LABEL_3:\n-mov 0x1, stor[1]\n+mov 0x2, stor[1]\n+gosub inl[:LABEL_3]\n return"));
  }

  @Test
  void refusesASecondPlaceEvenIfOneIsOnTheExpectedLine() {
    refuses("mov 0x1, stor[1]\nyield\nmov 0x1, stor[1]\nyield", "@@ -1,2 +1,2 @@\n-mov 0x1, stor[1]\n+mov 0x2, stor[1]\n yield");
  }

  @Test
  void textboxSizesMayDifferButNotTheirPositionOrText() throws IOException {
    final String patch = "@@ -1,3 +1,3 @@\n LABEL_1:\n call 200, 0x1, 0x2, 0x3, 0x4, 0x5, 0x6, inl[:LABEL_1]\n-yield\n+return";
    assertEquals(List.of("LABEL_9:", "call 200, 0x1, 0x2, 0x3, 0x4, 0x8, 0x9, inl[:LABEL_9]", "return"),
        apply("LABEL_9:\ncall 200, 0x1, 0x2, 0x3, 0x4, 0x8, 0x9, inl[:LABEL_9]\nyield", patch));
    refuses("LABEL_9:\ncall 200, 0x1, 0x2, 0x3, 0x4, 0x8, 0x9, inl[:LABEL_8]\nyield", patch);
    refuses("LABEL_9:\ncall 200, 0x1, 0x2, 0x3, 0x7, 0x8, 0x9, inl[:LABEL_9]\nyield", patch);
  }

  @Test
  void codeAndPointerLabelsAreNotInterchangeable() {
    refuses("gosub inl[:PTR_1]\nyield", "@@ -1,2 +1,2 @@\n gosub inl[:LABEL_1]\n-yield\n+return");
  }

  @Test
  void onlySeparateBlocksGoAtTheEnd() throws IOException {
    final String block = "@@ -9,3 +9,5 @@\n data 0x5\n data 0x6\n data 0x7\n+NEW_BLOCK:\n+return";
    assertEquals(List.of("yield", "data 0x9", "NEW_BLOCK:", "return"), apply("yield\ndata 0x9", block));
    refuses("data 0x9\nyield", block);
    refuses("yield\ndata 0x9", "@@ -9,3 +9,4 @@\n data 0x5\n data 0x6\n data 0x7\n+data 0x8");
  }

  @Test
  void refusesToMoveAnUnprovenBlockToTheEnd() {
    // Too little before the change to know that nothing follows it
    refuses("yield\ndata 0x9", "@@ -9,1 +9,3 @@\n data 0x5\n+NEW_BLOCK:\n+return");
    refuses("yield\ndata 0x9", "@@ -9,0 +9,2 @@\n+NEW_BLOCK:\n+return");
    // The patch says there are more lines than it shows
    refuses("yield\ndata 0x9", "@@ -9,4 +9,6 @@\n data 0x5\n data 0x6\n data 0x7\n+NEW_BLOCK:\n+return");
  }

  @Test
  void refusesABlockThatBelongsInTheMiddle() throws IOException {
    final String block = "@@ -1,3 +1,5 @@\n mov 0x1, stor[1]\n yield\n return\n+NEW_BLOCK:\n+return";
    refuses("mov 0x1, stor[1]\nyield\nreturn\nLABEL_1:\nreturn", block);
    // It's in the middle too, but it also fits at the end
    assertEquals(List.of("mov 0x1, stor[1]", "yield", "return", "mov 0x1, stor[1]", "yield", "return", "NEW_BLOCK:", "return"),
        apply("mov 0x1, stor[1]\nyield\nreturn\nmov 0x1, stor[1]\nyield\nreturn", block));
  }

  @Test
  void refusesAnAddedLabelThatAlreadyExists() throws IOException {
    final String patch = "@@ -1,2 +1,4 @@\n mov 0x1, stor[1]\n+LABEL_5:\n+yield\n return";
    assertEquals(List.of("mov 0x1, stor[1]", "LABEL_5:", "yield", "return"), apply("mov 0x1, stor[1]\nreturn", patch));
    refuses("mov 0x1, stor[1]\nreturn\nLABEL_5:\nrewind", patch);
    refuses("LABEL_5:\ndata 0x9", "@@ -9,3 +9,5 @@\n data 0x5\n data 0x6\n data 0x7\n+LABEL_5:\n+return");
  }

  @Test
  void anExistingLabelCanBeMoved() throws IOException {
    final String patch = "@@ -1,3 +1,3 @@\n-LABEL_3:\n mov 0x1, stor[1]\n+LABEL_3:\n return";
    assertEquals(List.of("mov 0x1, stor[1]", "LABEL_7:", "return"), apply("LABEL_7:\nmov 0x1, stor[1]\nreturn", patch));
    refuses("LABEL_7:\nmov 0x1, stor[1]\nreturn", "@@ -1,3 +1,4 @@\n LABEL_3:\n mov 0x1, stor[1]\n+LABEL_3:\n return");
  }

  @Test
  void refusesUnpairedLabelsInABlockAtTheEnd() throws IOException {
    // The block goes on the line that the patch names, which doesn't mean that LABEL_2 is the same
    refuses("LABEL_2:\ndata 0x9", "@@ -3,3 +3,5 @@\n data 0x5\n data 0x6\n data 0x7\n+NEW_BLOCK:\n+jmp inl[:LABEL_2]");
    assertEquals(List.of("LABEL_2:", "data 0x9", "LABEL_8:", "jmp inl[:LABEL_8]"),
        apply("LABEL_2:\ndata 0x9", "@@ -3,3 +3,5 @@\n data 0x5\n data 0x6\n data 0x7\n+LABEL_8:\n+jmp inl[:LABEL_8]"));
  }

  @Test
  void aBlockAtTheEndCanUseTheLabelsBeforeIt() throws IOException {
    final String patch = "@@ -1,3 +1,5 @@\n LABEL_3:\n yield\n return\n+NEW_BLOCK:\n+jmp inl[:LABEL_3]";
    assertEquals(List.of("LABEL_7:", "yield", "return", "NEW_BLOCK:", "jmp inl[:LABEL_7]"), apply("LABEL_7:\nyield\nreturn", patch));
    refuses("LABEL_7:\nrewind\nreturn", patch);
  }

  @Test
  void refusesACutOffPatch() throws IOException {
    final String source = "mov 0x1, stor[1]\nyield\nreturn";
    final String patch = "@@ -1,3 +1,3 @@\n-mov 0x1, stor[1]\n+mov 0x2, stor[1]\n yield";
    assertEquals(List.of("mov 0x2, stor[1]", "yield", "return"), apply(source, patch + "\n return"));
    refuses(source, patch);
    // Not only the last section
    refuses(source + "\nrewind", patch + "\n@@ -4,1 +4,1 @@\n-rewind\n+consume");
  }

  @Test
  void commentsAreNotMissingLines() throws IOException {
    final List<String> expected = List.of("mov 0x2, stor[1]", "yield");
    // A note in the patch isn't part of the script, but a comment in the script counts
    assertEquals(expected, apply("mov 0x1, stor[1]\nyield", "@@ -1,2 +1,2 @@\n# Note\n-mov 0x1, stor[1]\n+mov 0x2, stor[1]\n yield"));
    assertEquals(expected, apply("mov 0x1, stor[1]\nyield", "@@ -1,4 +1,3 @@\n # Kept\n-# Removed\n-mov 0x1, stor[1]\n+mov 0x2, stor[1]\n yield"));
  }

  @Test
  void thePatchesInUseAreComplete() throws IOException {
    final String inUse = Files.readString(Path.of("patches/scripts.csv"));

    for(final Path root : List.of(Path.of("patches"), Path.of("src/main/resources/legend/game/unpacker/chinese"))) {
      try(final Stream<Path> files = Files.walk(root.resolve("scripts"))) {
        for(final Path file : files.filter(file -> file.toString().endsWith(".diff") && inUse.contains(root.relativize(file).toString().replace('\\', '/'))).toList()) {
          final List<String> patch = Files.readAllLines(file);
          final IOException e = assertThrows(IOException.class, () -> RelocatingPatcher.apply(List.of(), patch));
          assertEquals("section 1 doesn't fit", e.getMessage(), file.toString());
        }
      }
    }
  }
}
