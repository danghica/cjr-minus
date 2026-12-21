"""Runner unit tests; no Cangjie/Lean installation required."""
from contextlib import redirect_stdout
import csv
from io import StringIO
from pathlib import Path
import tempfile
from types import SimpleNamespace
import unittest
from unittest.mock import patch

from run import checked_times, expected, measure_memory, peak_rss, run_memory


class Measurements(unittest.TestCase):
    def test_oracles(self):
        self.assertEqual(expected("baseline", 1), (0, 0))
        self.assertEqual(expected("lookup", 5), (21, 1))
        self.assertEqual(expected("grow", 4), (30, 4))
        self.assertEqual(expected("hot", 4), (36, 1))
        self.assertEqual(expected("split", 4), (36, 2))

    def test_validation(self):
        self.assertEqual(checked_times("100,30,4\n200,30,4\n", ["map"], "grow", 4, 2), [100, 200])
        self.assertEqual(checked_times("0,0,0\n", ["map"], "baseline", 1, 1), [0])
        for output in ("100,31,4\n", "100,30,3\n", "0,30,4\n", ""):
            with self.assertRaises(ValueError):
                checked_times(output, ["map"], "grow", 4, 1)

    def test_darwin_rss_is_bytes(self):
        self.assertEqual(peak_rss("  12345678  maximum resident set size\n", "Darwin"), 12345678)

    def test_linux_rss_is_kib(self):
        self.assertEqual(peak_rss("\tMaximum resident set size (kbytes): 12345\n", "Linux"), 12345 * 1024)

    def test_missing_rss(self):
        with self.assertRaises(ValueError):
            peak_rss("unrecognized output", "Darwin")

    def test_fresh_child_fixed_work(self):
        with patch("run.platform.system", return_value="Darwin"), patch("run.subprocess.run") as run:
            run.return_value.stdout = "100,30,4\n"
            run.return_value.stderr = "12345678 maximum resident set size\n"
            self.assertEqual(measure_memory((["map"], {"PATH": "/bin"}), "grow", 4, 3), 12345678)
            self.assertEqual(run.call_args.args[0], ["/usr/bin/time", "-l", "map", "grow", "4", "3", "1"])
            self.assertEqual(run.call_args.kwargs["env"]["LC_ALL"], "C")

    def test_darwin_restores_runtime_path_after_sip(self):
        with patch("run.platform.system", return_value="Darwin"), patch("run.subprocess.run") as run:
            run.return_value.stdout = "100,30,4\n"
            run.return_value.stderr = "12345678 maximum resident set size\n"
            measure_memory((["map"], {"DYLD_LIBRARY_PATH": "/runtime"}), "grow", 4, 1)
            self.assertEqual(run.call_args.args[0], ["/usr/bin/time", "-l", "/usr/bin/env",
                             "DYLD_LIBRARY_PATH=/runtime", "map", "grow", "4", "1", "1"])

    def test_memory_csv_records_each_process_and_equal_work(self):
        with tempfile.TemporaryDirectory() as temporary:
            args = SimpleNamespace(memory_output=Path(temporary) / "rss.csv", cases=["grow"],
                                   memory_sizes=[4], memory_samples=2, memory_batch=3)
            commands = {"native": (["native"], {}), "extracted": (["extracted"], {}),
                        "ordinary": (["lean"], {})}
            with patch("run.measure_memory", return_value=1048576) as measure, redirect_stdout(StringIO()):
                run_memory(args, commands)
            with args.memory_output.open() as stream:
                rows = list(csv.DictReader(stream))
            self.assertEqual(len(rows), 8)  # baseline + grow, two modes, two processes each
            self.assertEqual({row["workloads"] for row in rows}, {"7"})
            self.assertEqual({row["peak_rss_bytes"] for row in rows}, {"1048576"})
            self.assertEqual([call.args[0][0][0] for call in measure.call_args_list[:4]],
                             ["native", "extracted", "extracted", "native"])


if __name__ == "__main__":
    unittest.main()
