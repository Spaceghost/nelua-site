"""Regression tests for the diagrams and their plain-language summaries."""
import unittest
from xml.etree import ElementTree as ET

from nelibc_charts import availability_bar, coverage_card, describe_rounds, tiles


class CoverageChartTests(unittest.TestCase):
    def test_cells_match_counts_on_both_grids(self):
        for columns in (94, 47):
            for counts in ((1362, 0, 140), (925, 561, 16), (925, 577, 0),
                           (420, 856, 226), (0, 94, 1), (0, 0, 94)):
                with self.subTest(columns=columns, counts=counts):
                    groups = dict(zip(('owned', 'runtime', 'missing'), counts))
                    svg = ET.fromstring(tiles(groups, 'example', columns))
                    patterns = {f'url(#{p.get("id")})': p.find('rect').get('class')
                                for p in svg.findall('defs/pattern')}
                    cells = {}
                    for rect in svg.findall('rect'):
                        x, y, w, h = (int(rect.get(k)) // 8 for k in ('x', 'y', 'width', 'height'))
                        self.assertLessEqual(x + w, columns)
                        for row in range(y, y + h):
                            for col in range(x, x + w):
                                pos = row * columns + col
                                self.assertNotIn(pos, cells)
                                cells[pos] = patterns[rect.get('fill')]
                    expected = [f'fill-{key}' for key, n in groups.items() for _ in range(n)]
                    self.assertEqual(cells, dict(enumerate(expected)))

    def test_wrappers_count_once_and_overlapping_runtime_names_do_not_add_coverage(self):
        data = {'musl': dict(inventory_total=10, nelibc_exports=6,
                             wrappers=['fread'], combined_runtime_exports=9)}
        chart = coverage_card(data, '2026-12-27')
        self.assertIn('70.0<span>%</span>', chart)
        self.assertIn('Runtime only <b>2</b>', chart)
        self.assertIn('Missing <b>1</b>', chart)
        bar = ET.fromstring(availability_bar(7, 9, 10))
        self.assertEqual([(r.get('x', '0'), r.get('width')) for r in bar],
                         [('0', '7'), ('7', '2'), ('9', '1')])
        data['musl']['combined_runtime_exports'] = 6
        with self.assertRaises(ValueError):
            coverage_card(data, '2026-12-27')


class TimingChartTests(unittest.TestCase):
    def test_use_ranges_before_rounding_and_treat_ties_as_inconclusive(self):
        names = {'a': 'First', 'b': 'Second', 'c': 'Third'}
        samples = [dict(profile='a', ratio_min=1.0001, ratio_max=2),
                   dict(profile='b', ratio_min=.8, ratio_max=.9999),
                   dict(profile='c', ratio_min=1, ratio_max=1.5)]
        text = describe_rounds(names, samples)
        self.assertIn('With First, Nelibc was faster', text)
        self.assertIn('With Second, Nelibc was slower', text)
        self.assertIn('varied or tied with Third', text)


if __name__ == '__main__':
    unittest.main()
