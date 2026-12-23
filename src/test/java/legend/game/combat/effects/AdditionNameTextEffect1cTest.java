package legend.game.combat.effects;

import legend.game.unpacker.ChineseDiscs;
import org.junit.jupiter.api.Test;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Properties;
import java.util.Set;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

/** Uses only the committed resources, no disc data */
class AdditionNameTextEffect1cTest {
  private static Properties lang(final String name) throws IOException {
    final Properties out = new Properties();
    try(final BufferedReader reader = reader(name)) {
      out.load(reader);
    }
    return out;
  }

  private static BufferedReader reader(final String name) {
    return new BufferedReader(new InputStreamReader(AdditionNameTextEffect1cTest.class.getResourceAsStream(name), StandardCharsets.UTF_8));
  }

  private static List<String> additions(final Properties lang) {
    return lang.stringPropertyNames().stream().filter(key -> key.matches("lod\\.additions\\.\\w+\\.name")).toList();
  }

  @Test
  void everyChineseAdditionNameCanBeDrawn() throws IOException {
    final Set<Character> font = new HashSet<>();
    for(final char chr : ChineseDiscs.characters()) {
      font.add(chr);
    }
    font.remove(ChineseDiscs.NO_CHARACTER);

    final Properties menus = lang("/chinese/menus.lang");
    assertFalse(additions(menus).isEmpty());
    for(final String key : additions(menus)) {
      for(final char chr : menus.getProperty(key).toCharArray()) {
        assertTrue(AdditionNameTextEffect1c.isBattleLetter(chr) || font.contains(chr), "No character " + chr + " for " + key);
      }
    }

    // The other names are read from the discs, with the same characters
    final List<String> fromDiscs = new ArrayList<>();
    try(final BufferedReader reader = reader("/chinese/disc-text.tsv")) {
      reader.lines().map(line -> line.split("\t")[0]).forEach(fromDiscs::add);
    }
    for(final String key : additions(lang("/lod/lang/en.lang"))) {
      assertTrue(menus.containsKey(key) || fromDiscs.contains(key), "No Chinese name for " + key);
    }
  }

  @Test
  void englishNamesKeepTheBattleLetters() throws IOException {
    final Properties english = lang("/lod/lang/en.lang");
    assertFalse(additions(english).isEmpty());
    for(final String key : additions(english)) {
      for(final char chr : english.getProperty(key).toCharArray()) {
        assertTrue(AdditionNameTextEffect1c.isBattleLetter(chr), "No battle letter " + chr + " for " + key);
      }
    }

    assertFalse(AdditionNameTextEffect1c.isBattleLetter('一'));
    // Without the Chinese discs, nothing uses the font
    assertFalse(AdditionNameTextEffect1c.usesFont('一'));
  }
}
