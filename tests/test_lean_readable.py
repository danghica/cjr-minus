"""End-to-end tests for the optional reader. Run with the project toolchain on PATH."""

import json
from pathlib import Path
import re
import subprocess
import tempfile
import unittest
from unittest.mock import patch
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
from tools.lean_readable import explanations

CLI = ROOT / "lean-readable"
SOURCE = """
import Std
namespace Sample
section
variable {α : Type} [Inhabited α]
/-- A <tag> and a string literal. -/
private def message (_ : α) := "<script>→ ∀ /-</script>"
def choose (f : Nat → Nat) (x : Nat) := f (f x)
def useChoose := choose Nat.succ 0
def pairArg (f : Nat × Nat → Nat) := f (1, 2)
def helperResult (x : Nat) := helper x
where
  helper (n : Nat) := n + 1
def count : List Nat → Nat
  | [] => 0
  | _ :: xs => count xs + 1
def HasNext (n : Nat) : Prop := ∃ m, n < m ∧ m = n+1
set_option maxRecDepth 1000 in
theorem both (p q : Prop) (hp : p) (hq : q) : p ∧ (q ∨ p) := by
  have hiddenProofStep := hp
  exact ⟨hiddenProofStep, Or.inl hq⟩
theorem wrapped (f : Nat → Nat) : (∀ n, f n = n) → f 0 = 0 :=
  fun premise => premise 0
theorem proofOnly (p : Prop) (hp : p) : p := (both p p hp hp).1
theorem contextual (x : α) : x = x := rfl
theorem witness : ∃ x : Nat, x = x := ⟨0, rfl⟩
mutual
  def first : Nat := 0
  def second : Nat := 1
end
end
namespace Nested
def choose := true
end Nested
end Sample
"""


class LeanReadableTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.tmp = tempfile.TemporaryDirectory()
        cls.addClassCleanup(cls.tmp.cleanup)
        cls.work = Path(cls.tmp.name)
        cls.source = cls.work / "Example.lean"
        cls.source.write_text(SOURCE, encoding="utf-8")
        cls.site = cls.work / "site"
        subprocess.run([CLI, "build", "--sources", cls.source, "--output", cls.site],
                       cwd=ROOT, check=True, capture_output=True, text=True)
        cls.html = next((cls.site / "modules").rglob("*.html")).read_text(encoding="utf-8")

    def test_definitions(self):
        for text in ["f(f(x))", "case [] =&gt; 0", "case _ :: xs =&gt; count(xs) + 1",
                     "holds when", "there exists m : Nat", "Sample.first", "Sample.second",
                     "Sample.message", "f((1, 2))", "helper (n : Nat) := n + 1",
                     '<a href="#Sample.choose">Sample.choose</a>',
                     "private def message", "&lt;script&gt;→ ∀ /-&lt;/script&gt;"]:
            self.assertIn(text, self.html)
        self.assertNotIn("<script>", self.html)

    def test_scope_proof_omission_and_index(self):
        for text in ["assume hp : p", "all of\n  p\n  at least one of\n    q\n    p",
                     "given f : Nat → Nat", "for every n : Nat", "given implicit α : Type",
                     "then there exists x : Nat", "<summary>Lean source</summary>"]:
            self.assertIn(text, self.html)
        self.assertNotIn("hiddenProofStep", self.html)
        self.assertNotIn("premise 0", self.html)
        index = (self.site / "index.html").read_text(encoding="utf-8")
        self.assertIn("Example.lean.html#Sample.Nested.choose", index)

    def test_dependency_map(self):
        data = re.search(r'<script id="dependency-data" type="application/json">(.*?)</script>', self.html).group(1)
        nodes = json.loads(data)
        self.assertIn("Sample.choose", nodes["Sample.useChoose"]["statement"])
        self.assertIn("Sample.both", nodes["Sample.proofOnly"]["proof"])
        self.assertNotIn("Sample.both", nodes["Sample.proofOnly"]["statement"])
        self.assertIn('id="graph-edges"', self.html)

    def test_generated_text_is_cached_and_invalidated(self):
        d = dict(identity="Demo.same", kind="definition", type="Nat → Nat", doc="",
                 source="def same (x : Nat) := x", readable="return x", name="Demo.same")
        cache = self.work / "explanations"
        with patch.object(explanations, "query", return_value={"Demo.same": "Returns its input."}) as query:
            explanations.explain([d], cache, "auto")
            self.assertEqual(d.pop("explanation"), "Returns its input.")
            explanations.explain([d], cache, "offline")
            self.assertEqual(d.pop("explanation"), "Returns its input.")
            d["source"] += " + 1"
            explanations.explain([d], cache, "offline")
            self.assertNotIn("explanation", d)
            query.assert_called_once()

    def test_selection(self):
        text = subprocess.check_output([CLI, "render", self.source, "--name", "Sample.choose"],
                                       cwd=ROOT, text=True)
        self.assertIn("f(f(x))", text)
        self.assertNotIn("Sample.Nested.choose", text)
        ambiguous = subprocess.run([CLI, "render", self.source, "--name", "choose"],
                                   cwd=ROOT, text=True, capture_output=True)
        self.assertNotEqual(ambiguous.returncode, 0)
        self.assertIn("Sample.Nested.choose", ambiguous.stderr)

    def test_invalid_source_fails_before_writing(self):
        bad = self.work / "Broken.lean"
        bad.write_text("theorem broken : False := True.intro\n", encoding="utf-8")
        dest = self.work / "broken.html"
        proc = subprocess.run([CLI, "render", bad, "--output", dest], cwd=ROOT,
                              text=True, capture_output=True)
        self.assertNotEqual(proc.returncode, 0)
        self.assertIn("Broken.lean", proc.stderr)
        self.assertFalse(dest.exists())


if __name__ == "__main__":
    unittest.main()
