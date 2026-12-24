"""Run after swift build. Uses only Python's standard library."""
import json
from pathlib import Path
import subprocess
import unittest

ROOT = Path(__file__).resolve().parents[1]
TOOL = ROOT / ".build/debug/turncheck"
GOOD = (ROOT / "Examples/passing.jsonl").read_text(encoding="utf-8")
BAD = (ROOT / "Examples/regressions.jsonl").read_text(encoding="utf-8")


def run(data):
    return subprocess.run([TOOL, "--json", "-"], input=data, capture_output=True,
                          encoding="utf-8", timeout=10)


class CommandTests(unittest.TestCase):
    def test_success(self):
        result = run(GOOD)
        self.assertEqual(result.returncode, 0)
        self.assertEqual([r["violations"] for r in json.loads(result.stdout)], [[], [], []])

    def test_regressions(self):
        result = run(BAD)
        self.assertEqual(result.returncode, 1)
        self.assertEqual(json.loads(result.stdout), [
            {"id": "egyptian-hint", "violations": []},
            {"id": "stale-page", "violations": ["exercise_mismatch", "language_mismatch"]},
            {"id": "premature-solution", "violations": ["unexpected_move", "unexpected_steps"]},
        ])

    def test_input_errors_leave_no_partial_results(self):
        for data in ["", "  ", GOOD + GOOD, GOOD + "{", GOOD + "{}", GOOD.replace("hint", "unknown")]:
            with self.subTest(length=len(data)):
                result = run(data)
                self.assertEqual(result.returncode, 2)
                self.assertEqual(result.stdout, "")
                self.assertTrue(result.stderr)

    def test_input_is_not_echoed(self):
        result = run(GOOD + "sensitive free text")
        self.assertNotIn("sensitive", result.stderr)
        self.assertIn("line 4", result.stderr)


if __name__ == "__main__":
    unittest.main()
