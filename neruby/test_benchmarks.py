import json
import unittest
from statistics import median

from build import SNAPSHOT, render


class SnapshotTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = json.loads(SNAPSHOT.read_text())

    def test_hosted_medians_match_warmed_calls(self):
        for case in self.data["hosted"].values():
            for row in case["participants"].values():
                samples = row["samples_elapsed_ns"]
                self.assertEqual(len(samples), 21)
                self.assertAlmostEqual(median(samples) / case["iterations"], row["median_ns_per_call"])

    def test_standalone_medians_only_include_valid_runs(self):
        for case in self.data["standalone"].values():
            for engine, row in case["participants"].items():
                if "status" in row:
                    self.assertIn("Output check failed", row["status"])
                    self.assertNotIn("median_ms", row)
                    continue
                with self.subTest(case=case["name"], engine=engine):
                    self.assertEqual(len(row["samples_ms"]), case["rounds"])
                    self.assertAlmostEqual(median(row["samples_ms"]), row["median_ms"], delta=.000051)

    def test_every_workload_is_in_the_static_page(self):
        html = render(self.data)
        for suite in ("hosted", "standalone"):
            for key in self.data[suite]:
                self.assertIn(f'data-workload="{key}"', html)
        self.assertIn("No result", html)
        self.assertNotIn("@@", html)
