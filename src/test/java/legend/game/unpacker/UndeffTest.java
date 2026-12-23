package legend.game.unpacker;

import legend.core.MathHelper;
import org.junit.jupiter.api.Test;

import java.util.ArrayList;
import java.util.HashSet;
import java.util.LinkedList;
import java.util.List;
import java.util.Queue;
import java.util.Set;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;

class UndeffTest {
  /**
   * Another thread can take a file the moment it enters the queue. This queue checks each file at that moment, like the
   * fastest possible thread, so the result doesn't depend on timing.
   */
  @Test
  void packedModelIsRecognisedAsSoonAsItIsQueued() {
    final List<String> recognised = new ArrayList<>();
    final Queue<PathNode> queue = new LinkedList<>() {
      @Override
      public boolean add(final PathNode node) {
        if(CtmdTransformer.ctmdDiscriminator(node, Set.of())) {
          recognised.add(node.fullPath);
        }

        return super.add(node);
      }
    };

    final PathNode root = new PathNode("", "", null, null);
    final Transformations transformations = new Transformations(root, queue);

    Unpacker.undeff(new PathNode("effect", "effect", new FileData(deff(packedModel(), new byte[0x40], packedModel())), root), transformations, new HashSet<>());

    assertEquals(List.of("effect/0", "effect/2"), recognised);
    assertEquals(3, queue.size());
    assertEquals(3, transformations.getRemaining());
  }

  @Test
  void otherChildrenAreNotMarked() {
    final PathNode root = new PathNode("", "", null, null);
    final Transformations transformations = new Transformations(root, new LinkedList<>());

    final PathNode child = transformations.addChild(new PathNode("archive", "archive", null, root), "0", new FileData(packedModel()));

    assertEquals(Set.of(), child.flags);
    assertFalse(CtmdTransformer.ctmdDiscriminator(child, Set.of()));
  }

  /** Just the header fields that identify a packed model */
  private static byte[] packedModel() {
    final byte[] data = new byte[0x40];
    MathHelper.setInt(data, 0xc, 0x14); // Container offset
    MathHelper.setInt(data, 0x14, 0xc); // Container header size
    MathHelper.setInt(data, 0x20, 0x41); // TMD ID
    MathHelper.setInt(data, 0x24, 0x2); // Packed flag
    return data;
  }

  private static byte[] deff(final byte[]... files) {
    int offset = 8 + files.length * 8;
    int size = offset;
    for(final byte[] file : files) {
      size += file.length;
    }

    final byte[] data = new byte[size];
    MathHelper.setInt(data, 0, 0x46464544);
    MathHelper.setInt(data, 4, files.length << 16);

    for(int i = 0; i < files.length; i++) {
      MathHelper.setInt(data, 8 + i * 8 + 4, offset);
      System.arraycopy(files[i], 0, data, offset, files[i].length);
      offset += files[i].length;
    }

    return data;
  }
}
