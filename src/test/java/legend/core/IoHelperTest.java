package legend.core;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

class IoHelperTest {
  @Test
  void chineseNamesGetTheirOwnFiles() {
    assertNotEquals(IoHelper.slugName("测试", true), IoHelper.slugName("存档", true));
    assertNotEquals(IoHelper.slugName("测试 2", true), IoHelper.slugName("存档 2", true));
    assertEquals(IoHelper.slugName("测试", true), IoHelper.slugName("测试", true));
    assertTrue(IoHelper.slugName("测试 2", true).matches("[a-z0-9_]+"));
  }

  @Test
  void spacesAroundANameDoNotMakeItDifferent() {
    final String expected = IoHelper.slugName("测试", true);
    assertEquals(expected, IoHelper.slugName("测试 ", true));
    assertEquals(expected, IoHelper.slugName(" 测试", true));
    assertEquals(expected, IoHelper.slugName("　测试　", true));
    assertNotEquals(expected, IoHelper.slugName("测 试", true));
  }

  @Test
  void otherNamesAreUnchanged() {
    assertEquals("seles_3", IoHelper.slugName("Seles 3", true));
    assertEquals("seles_3", IoHelper.slugName("Seles 3", false));
    assertEquals("", IoHelper.slugName("测试", false));
  }
}
