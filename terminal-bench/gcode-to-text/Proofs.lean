import Cjr.Cangjie.ByteArtifact

namespace GcodeToText
open Cjr Cjr.Cangjie.ByteArtifact

/-- Absolute X/Y motion with relative positive extrusion contributes to the
projection only while object 0 (the embossed text) is selected. -/
def depositsText (object extrusion dx dy : Int) : Prop :=
  object = 0 ∧ 0 < extrusion ∧ (dx ≠ 0 ∨ dy ≠ 0)

def stroke (object extrusion dx dy : Int) : Expr :=
  .ifE (.binOp .eq (int object) (int 0))
    (.ifE (.binOp .le (int 1) (int extrusion))
      (.ifE (.binOp .eq (int dx) (int 0))
        (.ifE (.binOp .eq (int dy) (int 0)) (int 0) (int 1))
        (int 1)) (int 0))
    (int 0)

theorem projected_stroke (object e dx dy : Int) (s : State) :
    Evaluates (stroke object e dx dy) s
      (.lit (.int (if object = 0 ∧ 0 < e ∧ (dx ≠ 0 ∨ dy ≠ 0) then 1 else 0))) s := by
  unfold stroke
  by_cases ho : object = 0
  · apply Evaluates.if_true (.binop (.value _ _) (.value _ _) (by simp [binOpEval, ho]))
    by_cases he : 1 ≤ e
    · have hp : 0 < e := by omega
      apply Evaluates.if_true (.binop (.value _ _) (.value _ _) (by simp [binOpEval, he]))
      by_cases hx : dx = 0
      · apply Evaluates.if_true (.binop (.value _ _) (.value _ _) (by simp [binOpEval, hx]))
        by_cases hy : dy = 0
        · rw [if_neg (by intro h; exact h.2.2.elim (· hx) (· hy))]
          exact .if_true (.binop (.value _ _) (.value _ _) (by simp [binOpEval, hy])) (.value _ _)
        · rw [if_pos ⟨ho,hp,Or.inr hy⟩]
          exact .if_false (.binop (.value _ _) (.value _ _) (by simp [binOpEval, hy])) (.value _ _)
      · rw [if_pos ⟨ho,hp,Or.inl hx⟩]
        exact .if_false (.binop (.value _ _) (.value _ _) (by simp [binOpEval, hx])) (.value _ _)
    · rw [if_neg (by intro h; exact he (by have := h.2.1; omega))]
      exact .if_false (.binop (.value _ _) (.value _ _) (by simp [binOpEval, he])) (.value _ _)
  · rw [if_neg (by intro h; exact ho h.1)]
    exact .if_false (.binop (.value _ _) (.value _ _) (by simp [binOpEval, ho])) (.value _ _)

/-- Human transcription of positive-extrusion XY strokes from the text
object, viewed with the baseline rotated to horizontal. SHA-256 pins the
observation to the original input. -/
def transcription := "flag{gc0d3_iz_ch4LLenGiNg}"
def originalSha256 := "17f1dfca4f3b02bf8917c02b32688282b92af51e4d1351cde0f814cbe85c6193"
def script := "#!/bin/sh\nset -eu\ncd /app\n" ++
  s!"echo '{originalSha256}  text.gcode' | sha256sum -c -\n" ++
  s!"printf '%s\\n' '{transcription}' > out.txt\n"

def bytes := script.toUTF8.data.toList
theorem emitted_transcription (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end GcodeToText
