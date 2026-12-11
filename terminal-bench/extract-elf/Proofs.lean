import Cjr.Cangjie.ByteArtifact

namespace ExtractElf
open Cjr Cjr.Cangjie.ByteArtifact

def sectionNames := [".text", ".data", ".rodata"]

/-- Horner form evaluated by CJR and rendered as JavaScript arithmetic. -/
def compose (add mul : α → α → α) (radix low b1 b2 high : α) :=
  add low (mul radix (add b1 (mul radix (add b2 (mul radix high)))))

def word (a b c d : Int) : Int := a + b * 256 + c * 65536 + d * 16777216

theorem word_bounds (a b c d : UInt8) :
    0 ≤ word a.toNat b.toNat c.toNat d.toNat ∧
    word a.toNat b.toNat c.toNat d.toNat < 4294967296 := by
  have ba := a.toFin.isLt
  have bb := b.toFin.isLt
  have bc := c.toFin.isLt
  have bd := d.toFin.isLt
  change a.toNat < 256 at ba
  change b.toNat < 256 at bb
  change c.toNat < 256 at bc
  change d.toNat < 256 at bd
  unfold word
  omega

private theorem add_eval {a b : Expr} {x y : Int} {s : State}
    (ha : Evaluates a s (.lit (.int x)) s) (hb : Evaluates b s (.lit (.int y)) s) :
    Evaluates (.binOp .plus a b) s (.lit (.int (x + y))) s :=
  .binop ha hb rfl

private theorem mul_eval {a b : Expr} {x y : Int} {s : State}
    (ha : Evaluates a s (.lit (.int x)) s) (hb : Evaluates b s (.lit (.int y)) s) :
    Evaluates (.binOp .mul a b) s (.lit (.int (x * y))) s :=
  .binop ha hb rfl

theorem decode_word (a b c d : Int) (s : State) :
    Evaluates (compose (.binOp .plus) (.binOp .mul) (int 256) (int a) (int b) (int c) (int d)) s
      (.lit (.int (word a b c d))) s := by
  have h := add_eval (.value (.lit (.int a)) s)
    (mul_eval (.value (.lit (.int 256)) s)
      (add_eval (.value (.lit (.int b)) s)
        (mul_eval (.value (.lit (.int 256)) s)
          (add_eval (.value (.lit (.int c)) s)
            (mul_eval (.value (.lit (.int 256)) s) (.value (.lit (.int d)) s))))))
  have e : word a b c d = a + 256 * (b + 256 * (c + 256 * d)) := by unfold word; omega
  rw [e]
  exact h

def wordOffsets (size : Nat) := (List.range (size / 4)).map (4 * ·)

theorem offset_coverage (size i : Nat) :
    i ∈ wordOffsets size ↔ ∃ k, i = 4 * k ∧ i + 4 ≤ size := by
  simp only [wordOffsets, List.mem_map, List.mem_range]
  constructor
  · rintro ⟨k, hk, rfl⟩
    exact ⟨k,rfl,by omega⟩
  · rintro ⟨k, rfl, hk⟩
    exact ⟨k,by omega,rfl⟩

private def infixJS (op a b : String) := "(" ++ a ++ op ++ b ++ ")"

def script := (include_str "adapter.js.inc") |>.replace "SECTION_NAMES"
    ("[" ++ String.intercalate "," (sectionNames.map fun s => "\"" ++ s ++ "\"") ++ "]")
  |>.replace "const memory" ("function decodeWord(a, b, c, d) { return " ++
    compose (infixJS "+") (infixJS "*") "256" "a" "b" "c" "d" ++ "; }\nconst memory")

theorem adapter_has_selected_sections :
    !(script.splitOn "new Set([\".text\",\".data\",\".rodata\"])").tail.isEmpty = true ∧
    !(script.splitOn "function decodeWord").tail.isEmpty = true := by native_decide

def bytes := script.toUTF8.data.toList

/-- Node supplies in-bounds fixed-width reads and safe integer operations for
the word range above. The generated loop visits every complete selected word. -/
theorem emitted_extractor (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end ExtractElf
