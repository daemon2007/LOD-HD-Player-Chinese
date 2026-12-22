"""List every line of the engine's English language files in one table, ready for translating.

    python -I tools/lang/menu_table.py <output.csv> [--fill <words.csv>]

The table is UTF-8 with a BOM, so it opens correctly in Excel. Line breaks are written as \\n, as in the files.
--fill takes a CSV with Key, Chinese and Notes columns and copies them into the matching rows.
"""
import argparse
import csv
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
SOURCES = (
    'src/main/resources/lod/lang/en.lang',
    'src/main/resources/lod_core/lang/en.lang',
    'src/main/resources/turn_order/lang/en.lang',
    'lang/unpacker.en.lang',
)
COLUMNS = ('File', 'Line', 'Key', 'English', 'Chinese', 'Notes')
FORMAT_CODE = re.compile(r'%(?:%|(?:\d+\$)?[-#+ 0,(]*\d*(?:\.\d+)?[a-zA-Z])')
ESCAPE = re.compile(r'\\(u[0-9a-fA-F]{4}|.)', re.S)
SEPARATOR = re.compile(r'((?:\\.|[^\\=:\s])*)[ \t\f]*[=:]?[ \t\f]*(.*)', re.S)


def unescape(text):
    named = {'n': '\n', 't': '\t', 'r': '\r', 'f': '\f'}

    def one(match):
        code = match[1]
        return chr(int(code[1:], 16)) if len(code) == 5 else named.get(code, code)

    return ESCAPE.sub(one, text)


def parse(text):
    """Read a Java properties file. Returns [(line number, key, value)] and the number of comment and blank lines."""
    entries, others = [], 0
    lines = text.replace('\r\n', '\n').split('\n')
    if lines[-1] == '':
        lines.pop()
    at = 0
    while at < len(lines):
        start, line = at + 1, lines[at].lstrip(' \t\f')
        at += 1
        if not line or line[0] in '#!':
            others += 1
            continue
        # An odd number of backslashes at the end joins the next line
        while (len(line) - len(line.rstrip('\\'))) % 2 and at < len(lines):
            line = line[:-1] + lines[at].lstrip(' \t\f')
            at += 1
        key, value = SEPARATOR.fullmatch(line).groups()
        entries.append((start, unescape(key), unescape(value)))
    return entries, others


def notes(value):
    if not value:
        return 'Empty in English; leave empty'
    found = []
    codes = FORMAT_CODE.findall(value)
    if codes:
        found.append('Keep ' + ' '.join(codes))
    if '\n' in value:
        found.append(f'{value.count(chr(10)) + 1} lines')
    return '; '.join(found)


def build(root=REPO):
    rows, seen, summary = [], {}, []
    for name in SOURCES:
        entries, others = parse((root / name).read_text(encoding='utf-8-sig'))
        for line, key, value in entries:
            if key in seen:
                raise ValueError(f'{key} is in {name}:{line} and {seen[key]}')
            seen[key] = f'{name}:{line}'
            rows.append({'File': name, 'Line': line, 'Key': key, 'English': value.replace('\n', '\\n'),
                         'Chinese': '', 'Notes': notes(value)})
        summary.append((name, len(entries), others))
    return rows, summary


def fill(rows, words):
    by_key = {row['Key']: row for row in rows}
    for word in words:
        row = by_key.get(word['Key'])
        if row is None:
            raise ValueError(f"Unknown key {word['Key']}")
        row['Chinese'] = word['Chinese']
        row['Notes'] = '; '.join(filter(None, (row['Notes'], word.get('Notes', ''))))


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('output', type=Path)
    parser.add_argument('--fill', type=Path)
    arguments = parser.parse_args()

    rows, summary = build()
    if arguments.fill:
        with arguments.fill.open(encoding='utf-8-sig', newline='') as file:
            fill(rows, csv.DictReader(file))
    with arguments.output.open('w', encoding='utf-8-sig', newline='') as file:
        writer = csv.DictWriter(file, COLUMNS)
        writer.writeheader()
        writer.writerows(rows)

    for name, keys, others in summary:
        print(f'{name}: {keys} texts, {others} comment or blank lines')
    print(f'{len(rows)} texts, {sum(bool(row["Chinese"]) for row in rows)} with Chinese, '
          f'{sum(not row["English"] for row in rows)} empty in English')


if __name__ == '__main__':
    sys.exit(main())
