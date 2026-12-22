import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import menu_table


class MenuTableTest(unittest.TestCase):
    def test_reads_properties_like_java(self):
        entries, others = menu_table.parse('# c\n\na.b=One\\nTwo\nc.d = Three\n! c\ne:x=y\nf=\ng=a\\\n   b\nh=\\u5e2d \n')
        self.assertEqual(others, 3)
        self.assertEqual(entries, [(3, 'a.b', 'One\nTwo'), (4, 'c.d', 'Three'), (6, 'e', 'x=y'), (7, 'f', ''),
                                   (8, 'g', 'ab'), (10, 'h', '\u5e2d ')])

    def test_notes_name_what_must_be_kept(self):
        self.assertEqual(menu_table.notes('%.2f/%d FPS, 50%%'), 'Keep %.2f %d %%')
        self.assertEqual(menu_table.notes('a\nb'), '2 lines')
        self.assertTrue(menu_table.notes('').startswith('Empty'))

    def test_every_line_is_accounted_for(self):
        rows, summary = menu_table.build()
        for name, keys, others in summary:
            text = (menu_table.REPO / name).read_text(encoding='utf-8-sig')
            self.assertEqual(keys + others, len(text.splitlines()), name)
        self.assertEqual(len(rows), sum(keys for _, keys, _ in summary))

    def test_fill_rejects_unknown_keys(self):
        rows, _ = menu_table.build()
        menu_table.fill(rows, [{'Key': rows[0]['Key'], 'Chinese': 'x', 'Notes': 'n'}])
        self.assertEqual(rows[0]['Chinese'], 'x')
        with self.assertRaises(ValueError):
            menu_table.fill(rows, [{'Key': 'no.such.key', 'Chinese': 'x'}])


if __name__ == '__main__':
    unittest.main()
