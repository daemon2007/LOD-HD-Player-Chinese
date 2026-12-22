package legend.game.unpacker.scripts;

import legend.game.types.LodString;

import java.io.IOException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Applies a unified diff written for a US script to the Chinese version of that script, where the same code can be on different lines
 * and have differently-numbered labels. Every context line still has to match once labels are paired up, in exactly one place.
 */
final class RelocatingPatcher {
  private RelocatingPatcher() { }

  private static final Pattern HUNK = Pattern.compile("^@@ -(\\d+)(?:,\\d+)? \\+\\d+(?:,\\d+)? @@.*");
  private static final Pattern LABEL = Pattern.compile("\\b(?:LABEL|JMP|PTR|ENTRYPOINT|INLINE)_\\w+");

  /** Text that a patch only uses to find its place. The Chinese text is kept. */
  private static final String ANY_TEXT = "data str[*]";

  private record Hunk(int line, List<String> lines) {
    List<String> before() {
      return this.lines.stream().filter(line -> !line.startsWith("+")).map(line -> line.startsWith(" data str[") ? ANY_TEXT : line.substring(1)).toList();
    }
  }

  static List<String> apply(final List<String> source, final List<String> patch) throws IOException {
    final List<Hunk> hunks = parse(patch);
    final Map<String, String> labels = new HashMap<>();
    final int[] positions = new int[hunks.size()];

    int from = 0;
    for(int i = 0; i < positions.length; i++) {
      final List<String> before = hunks.get(i).before();
      int found = -1;
      Map<String, String> foundLabels = null;

      final int expected = hunks.get(i).line - 1;
      final Map<String, String> exact = expected >= from ? match(source, expected, before, labels) : null;
      if(exact != null && isIdentity(exact)) {
        found = expected;
        foundLabels = exact;
      } else {
        for(int position = from; position <= source.size() - before.size(); position++) {
          final Map<String, String> candidate = match(source, position, before, labels);

          if(candidate != null) {
            if(found != -1) {
              throw new IOException("section " + (i + 1) + " fits in more than one place");
            }

            found = position;
            foundLabels = candidate;
          }
        }
      }

      if(found == -1) {
        throw new IOException("section " + (i + 1) + " doesn't fit");
      }

      labels.putAll(foundLabels);
      positions[i] = found;
      from = found + before.size();
    }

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

      for(final String line : hunks.get(i).lines) {
        switch(line.charAt(0)) {
          case ' ' -> out.add(source.get(copied++));
          case '-' -> copied++;
          default -> out.add(line.startsWith("+data str[") ? convertText(line.substring(1)) : relabel(line.substring(1), labels, added, relabelled || positions[i] != hunks.get(i).line - 1));
        }
      }
    }

    out.addAll(source.subList(copied, source.size()));
    return out;
  }

  private static List<Hunk> parse(final List<String> patch) throws IOException {
    final List<Hunk> hunks = new ArrayList<>();

    for(final String line : patch) {
      final Matcher matcher = HUNK.matcher(line);

      if(matcher.matches()) {
        hunks.add(new Hunk(Integer.parseInt(matcher.group(1)), new ArrayList<>()));
      } else if(!hunks.isEmpty() && !line.startsWith("\\")) {
        // Some editors strip the space from empty context lines
        hunks.getLast().lines.add(line.isEmpty() ? " " : line);
      }
    }

    if(hunks.isEmpty()) {
      throw new IOException("patch has no sections");
    }

    return hunks;
  }

  /** @return the US to Chinese label pairs that make the lines equal, or null if they can't be */
  private static Map<String, String> match(final List<String> source, final int position, final List<String> before, final Map<String, String> known) {
    if(position + before.size() > source.size()) {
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

      if(!LABEL.matcher(expected).replaceAll("@").equals(LABEL.matcher(actual).replaceAll("@"))) {
        return null;
      }

      final Matcher us = LABEL.matcher(expected);
      final Matcher cn = LABEL.matcher(actual);
      while(us.find() && cn.find()) {
        final String oldCn = pairs.putIfAbsent(us.group(), cn.group());
        final String oldUs = reverse.putIfAbsent(cn.group(), us.group());

        if(oldCn != null && !oldCn.equals(cn.group()) || oldUs != null && !oldUs.equals(us.group())) {
          return null;
        }
      }
    }

    return pairs;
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
