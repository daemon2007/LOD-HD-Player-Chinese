package legend.game.unpacker.scripts;

import org.junit.jupiter.api.Test;

import java.io.IOException;
import java.util.List;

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
    final String block = "@@ -9,1 +9,3 @@\n data 0x5\n+NEW_BLOCK:\n+return";
    assertEquals(List.of("yield", "data 0x9", "NEW_BLOCK:", "return"), apply("yield\ndata 0x9", block));
    refuses("data 0x9\nyield", block);
    refuses("yield\ndata 0x9", "@@ -9,1 +9,2 @@\n data 0x5\n+data 0x6");
  }
}
