package legend.game.unpacker.scripts;

import legend.game.types.LodString;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.IntStream;

/**
 * Applies a unified diff written for a US script to the Chinese version of that script, where the same code can be on different lines
 * and have differently-numbered labels. Every line still has to match once labels are paired up, and there has to be exactly one way to
 * place all of the patch's sections in order. Text and textbox sizes may differ in lines that are only there to find the place. New
 * blocks at the end of a script are the exception: they go at the end even if what comes before them is different, as long as the
 * patch shows that they belong there, what comes before them isn't somewhere else in the script, and nothing can run into them.
 */
final class RelocatingPatcher {
  private RelocatingPatcher() { }

  private static final Pattern HUNK = Pattern.compile("^@@ -(\\d+)(?:,(\\d+))? \\+\\d+(?:,(\\d+))? @@.*");
  private static final Pattern LABEL = Pattern.compile("\\b(?:LABEL|JMP|PTR|ENTRYPOINT|INLINE)_\\w+");

  /** Text that a patch only uses to find its place. The Chinese text is kept. */
  private static final String ANY_TEXT = "data str[*]";
  /** Creates a textbox. The two parameters after its position are the size, which follows the text. The last is the text itself. */
  private static final Pattern TEXTBOX = Pattern.compile("^(call 200(?:, [^,]+){4}), [^,]+, [^,]+, (.+)$");
  /** Nothing after these lines runs unless something jumps to it */
  private static final Pattern STOPS = Pattern.compile("^(?:data|rel|jmp) .*|^(?:return|consume|rewind|deallocate)$");

  /** Diffs show this many unchanged lines before and after a change, unless the script starts or ends there */
  private static final int CONTEXT = 3;

  /** Sections with wrong line counts in patches that are shared with the US version, and the counts they really have without and with the change */
  private static final Map<String, List<Integer>> MISCOUNTED = Map.of(
    "@@ -229,7 +229,6 @@", List.of(7, 7), // DRGN21/696/2
    "@@ -700,9 +718,17 @@", List.of(9, 18), // DRGN22/672/3
    "@@ -1245,42 +1245,15 @@", List.of(42, 17), // DRGN22/801/1
    "@@ -392,9 +392,10 @@", List.of(6, 7), // DRGN22/861/1
    "@@ -1604,10 +1604,10 @@", List.of(7, 7) // DRGN22/873/1
  );

  private record Hunk(int line, List<String> lines) {
    /** Diffs show what follows a change, unless nothing does. There has to be enough before the change to tell. */
    boolean addsToEnd() {
      final int firstAdded = this.lines.stream().map(line -> line.charAt(0)).toList().indexOf('+');
      return firstAdded >= CONTEXT && this.lines.stream().limit(firstAdded).allMatch(line -> line.startsWith(" ")) && this.lines.stream().skip(firstAdded).allMatch(line -> line.startsWith("+"));
    }

    List<String> before() {
      return this.lines.stream().filter(line -> !line.startsWith("+")).map(line -> {
        if(line.startsWith(" data str[")) {
          return ANY_TEXT;
        }

        final Matcher textbox = TEXTBOX.matcher(line.substring(1));
        return line.startsWith(" ") && textbox.matches() ? sizeless(textbox) : line.substring(1);
      }).toList();
    }
  }

  private static String sizeless(final Matcher textbox) {
    return textbox.group(1) + ", *, *, " + textbox.group(2);
  }

  static List<String> apply(final List<String> source, final List<String> patch) throws IOException {
    final List<Hunk> hunks = parse(patch);
    final List<Placement> placements = new ArrayList<>();
    final int[] furthest = {0};
    final boolean addsToEnd = hunks.getLast().addsToEnd();
    place(source, hunks, addsToEnd, new int[hunks.size()], 0, 0, new HashMap<>(), placements, furthest);

    if(placements.isEmpty()) {
      throw new IOException("section " + (furthest[0] + 1) + " doesn't fit");
    }

    if(placements.size() > 1) {
      throw new IOException("fits in more than one place");
    }

    final int[] positions = placements.getFirst().positions;
    final Map<String, String> labels = placements.getFirst().labels;

    final boolean relabelled = !isIdentity(labels);
    final Set<String> added = new HashSet<>();
    for(final Hunk hunk : hunks) {
      for(final String line : hunk.lines) {
        if(line.startsWith("+") && line.endsWith(":")) {
          added.add(line.substring(1, line.length() - 1));
        }
      }
    }

    final List<String> out = new ArrayList<>();
    int copied = 0;
    for(int i = 0; i < positions.length; i++) {
      out.addAll(source.subList(copied, positions[i]));
      copied = positions[i];
      final boolean atEnd = addsToEnd && i == positions.length - 1;
      // What comes before a block at the end can be different, so unpaired labels can't be assumed to be the same
      final boolean moved = relabelled || atEnd || positions[i] != hunks.get(i).line - 1;

      for(final String line : hunks.get(i).lines) {
        switch(line.charAt(0)) {
          case ' ' -> {
            if(!atEnd) {
              out.add(source.get(copied++));
            }
          }
          case '-' -> copied++;
          default -> out.add(line.startsWith("+data str[") ? convertText(line.substring(1)) : relabel(line.substring(1), labels, added, moved));
        }
      }
    }

    out.addAll(source.subList(copied, source.size()));

    for(final String label : added) {
      final String paired = labels.get(label);
      if(paired == null ? source.contains(label + ':') : Collections.frequency(out, paired + ':') > 1) {
        throw new IOException("label " + label + " already exists");
      }
    }

    return out;
  }

  private record Placement(int[] positions, Map<String, String> labels) { }

  /** Finds the ways to place every section in order, stopping at two */
  private static void place(final List<String> source, final List<Hunk> hunks, final boolean addsToEnd, final int[] positions, final int index, final int from, final Map<String, String> labels, final List<Placement> placements, final int[] furthest) {
    if(index == positions.length) {
      placements.add(new Placement(positions.clone(), labels));
      return;
    }

    furthest[0] = Math.max(furthest[0], index);
    final List<String> before = hunks.get(index).before();

    // The end of the script is easy to find, and it's usually text, so what comes before doesn't need to match
    if(addsToEnd && index == positions.length - 1) {
      final Map<String, String> candidate = matchEnd(source, hunks.get(index), labels);

      if(candidate != null) {
        positions[index] = source.size();
        placements.add(new Placement(positions.clone(), candidate));
      }

      return;
    }

    // Nothing to find it by
    if(before.isEmpty()) {
      return;
    }

    for(int position = from; position <= source.size() - before.size() && placements.size() < 2; position++) {
      final Map<String, String> candidate = match(source, position, before, labels);

      if(candidate != null) {
        positions[index] = position;
        place(source, hunks, addsToEnd, positions, index + 1, position + before.size(), candidate, placements, furthest);
      }
    }
  }

  /**
   * The new lines have to be their own block, the script mustn't be able to run into them, and they mustn't belong somewhere else.
   *
   * @return the label pairs, with those from the end of the script if it's the same there, or null if the lines can't go at the end
   */
  private static Map<String, String> matchEnd(final List<String> source, final Hunk hunk, final Map<String, String> labels) {
    final String first = hunk.lines.stream().filter(line -> line.startsWith("+")).map(line -> line.substring(1)).filter(line -> !line.isBlank()).findFirst().orElse("");

    if(!first.endsWith(":") && !first.startsWith("#include ") || source.isEmpty() || !STOPS.matcher(source.getLast()).matches()) {
      return null;
    }

    final List<String> before = hunk.before();
    final int end = source.size() - before.size();
    final Map<String, String> atEnd = match(source, end, before, labels);

    if(atEnd != null) {
      return atEnd;
    }

    return IntStream.range(0, end).allMatch(position -> match(source, position, before, labels) == null) ? labels : null;
  }

  private static List<Hunk> parse(final List<String> patch) throws IOException {
    final List<Hunk> hunks = new ArrayList<>();
    String header = null;
    int oldCount = 0;
    int newCount = 0;

    for(final String line : patch) {
      final Matcher matcher = HUNK.matcher(line);

      if(matcher.matches()) {
        checkComplete(header, oldCount, newCount, hunks.size());
        header = line;
        oldCount = 0;
        newCount = 0;
        hunks.add(new Hunk(Integer.parseInt(matcher.group(1)), new ArrayList<>()));
        continue;
      }

      // Lines that start with # are notes in the patch, and don't count
      if(hunks.isEmpty() || line.startsWith("\\") || line.startsWith("#")) {
        continue;
      }

      if(!line.startsWith("+")) {
        oldCount++;
      }

      if(!line.startsWith("-")) {
        newCount++;
      }

      // The scripts are decompiled without comments
      if(!line.startsWith(" #") && !line.startsWith("-#")) {
        // Some editors strip the space from empty context lines
        hunks.getLast().lines.add(line.isEmpty() ? " " : line);
      }
    }

    checkComplete(header, oldCount, newCount, hunks.size());

    if(hunks.isEmpty()) {
      throw new IOException("patch has no sections");
    }

    return hunks;
  }

  /** Refuses a section that was cut off or changed by hand */
  private static void checkComplete(final String header, final int oldCount, final int newCount, final int section) throws IOException {
    if(header == null) {
      return;
    }

    final Matcher matcher = HUNK.matcher(header);
    if(matcher.matches() && (oldCount != count(matcher.group(2)) || newCount != count(matcher.group(3))) && !List.of(oldCount, newCount).equals(MISCOUNTED.get(header))) {
      throw new IOException("section " + section + " doesn't have the number of lines it says");
    }
  }

  private static int count(final String count) {
    return count == null ? 1 : Integer.parseInt(count);
  }

  /** @return the US to Chinese label pairs that make the lines equal, or null if they can't be */
  private static Map<String, String> match(final List<String> source, final int position, final List<String> before, final Map<String, String> known) {
    if(position < 0 || position + before.size() > source.size()) {
      return null;
    }

    final Map<String, String> pairs = new HashMap<>(known);
    final Map<String, String> reverse = new HashMap<>();
    known.forEach((us, cn) -> reverse.put(cn, us));

    for(int i = 0; i < before.size(); i++) {
      final String expected = before.get(i);
      final String actual = source.get(position + i);

      if(expected.equals(ANY_TEXT) && actual.startsWith("data str[")) {
        continue;
      }

      final Matcher textbox = TEXTBOX.matcher(actual);
      final String comparable = expected.contains(", *, *, ") && textbox.matches() ? sizeless(textbox) : actual;

      if(!LABEL.matcher(expected).replaceAll("@").equals(LABEL.matcher(comparable).replaceAll("@"))) {
        return null;
      }

      final Matcher us = LABEL.matcher(expected);
      final Matcher cn = LABEL.matcher(comparable);
      while(us.find() && cn.find()) {
        // Code, jump tables and pointer tables can't stand in for each other
        if(!kind(us.group()).equals(kind(cn.group()))) {
          return null;
        }

        final String oldCn = pairs.putIfAbsent(us.group(), cn.group());
        final String oldUs = reverse.putIfAbsent(cn.group(), us.group());

        if(oldCn != null && !oldCn.equals(cn.group()) || oldUs != null && !oldUs.equals(us.group())) {
          return null;
        }
      }
    }

    return pairs;
  }

  private static String kind(final String label) {
    return label.substring(0, label.indexOf('_'));
  }

  /** US characters mean something else on the Chinese discs. Text inside angle brackets is a control code. */
  private static String convertText(final String line) {
    final int start = line.indexOf('[') + 1;
    final int end = line.lastIndexOf(']');
    final StringBuilder out = new StringBuilder(line.substring(0, start));
    boolean control = false;

    for(int i = start; i < end; i++) {
      final char chr = line.charAt(i);
      control |= chr == '<';

      if(control) {
        out.append(chr);
      } else {
        out.append("<chr=0x").append(Integer.toHexString(LodString.toLodChar(chr))).append('>');
      }

      control &= chr != '>';
    }

    return out.append(line.substring(end)).toString();
  }

  private static boolean isIdentity(final Map<String, String> labels) {
    return labels.entrySet().stream().allMatch(entry -> entry.getKey().equals(entry.getValue()));
  }

  private static String relabel(final String line, final Map<String, String> labels, final Set<String> added, final boolean moved) throws IOException {
    final Matcher matcher = LABEL.matcher(line);
    final StringBuilder out = new StringBuilder();

    while(matcher.find()) {
      final String label = matcher.group();
      final String paired = labels.get(label);

      if(paired == null && moved && !added.contains(label)) {
        throw new IOException("can't tell which label " + label + " is");
      }

      matcher.appendReplacement(out, Matcher.quoteReplacement(paired == null ? label : paired));
    }

    return matcher.appendTail(out).toString();
  }
}
