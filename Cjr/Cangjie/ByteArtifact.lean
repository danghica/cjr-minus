import Cjr.Execution
import Cjr.Cangjie.Emit

namespace Cjr.Cangjie.ByteArtifact
open Cjr

def int (n : Int) : Expr := .val (.lit (.int n))

/-- Generate byte lookup from the proof source, indexed from the given offset. -/
def lookup (pos : Expr) (offset : Nat) : List UInt8 → Expr
  | [] => int (-1)
  | b :: tail => .ifE (.binOp .eq pos (int offset)) (int (b.toNat : Int))
      (lookup pos (offset + 1) tail)

def lookupSpec (pos : Nat) (offset : Nat) (bs : List UInt8) : Int :=
  if pos < offset then -1 else ((bs[pos - offset]?).map (fun b => (b.toNat : Int))).getD (-1)

theorem lookup_spec_cons (pos offset : Nat) (b : UInt8) (tail : List UInt8) :
    lookupSpec pos offset (b :: tail) =
      if pos = offset then (b.toNat : Int) else lookupSpec pos (offset + 1) tail := by
  unfold lookupSpec
  by_cases h : pos < offset
  · simp [h, show pos ≠ offset by omega, show pos < offset + 1 by omega]
  · by_cases he : pos = offset
    · subst pos; simp
    · have hn : ¬pos < offset + 1 := by omega
      have hd : pos - offset = (pos - (offset + 1)) + 1 := by omega
      simp [h, he, hn, hd]

theorem lookup_correct (pos offset : Nat) (bs : List UInt8) (s : State) :
    Evaluates (lookup (int pos) offset bs) s (.lit (.int (lookupSpec pos offset bs))) s := by
  induction bs generalizing offset with
  | nil =>
    have h : lookupSpec pos offset [] = -1 := by unfold lookupSpec; split <;> rfl
    rw [h]
    exact .value _ _
  | cons b bs ih =>
    rw [lookup, lookup_spec_cons]
    by_cases h : pos = offset
    · simp only [h, if_true]
      exact .if_true (.binop (.value _ _) (.value _ _) (by simp [binOpEval])) (.value _ _)
    · rw [if_neg h]
      have hn : (pos : Int) ≠ (offset : Int) := by exact_mod_cast h
      exact .if_false (.binop (.value _ _) (.value _ _) (by simp [binOpEval, hn])) (ih _)

theorem substitute_lookup (pos offset : Nat) (bs : List UInt8) :
    substBinder (some "pos") (.lit (.int pos)) (lookup (.var "pos") offset bs) =
      lookup (int pos) offset bs := by
  induction bs generalizing offset with
  | nil => rfl
  | cons b bs ih =>
    have ht := ih (offset + 1)
    change subst "pos" (.lit (.int pos)) _ = _ at ht
    simp only [lookup, substBinder, subst, substitute, substituteVal, int] at ht ⊢
    simp only [beq_self_eq_true, if_true, replacementExpr]
    rw [ht]

/-- Split long tables so neither the emitter nor the compiler sees a deep chain. -/
def lookupTree (pos : Expr) (offset : Nat) (bs : List UInt8) : Nat → Expr
  | 0 => lookup pos offset bs
  | level + 1 =>
    let left := bs.take (bs.length / 2)
    let right := bs.drop (bs.length / 2)
    let cut := offset + left.length
    .ifE (.binOp .le (int cut) pos) (lookupTree pos cut right level)
      (lookupTree pos offset left level)

theorem lookup_append (pos offset : Nat) (left right : List UInt8) :
    lookupSpec pos offset (left ++ right) =
      if offset + left.length ≤ pos then lookupSpec pos (offset + left.length) right
      else lookupSpec pos offset left := by
  unfold lookupSpec
  by_cases h : offset + left.length ≤ pos
  · have hl : left.length ≤ pos - offset := by omega
    rw [if_pos h, if_neg (by omega), if_neg (by omega), List.getElem?_append_right hl]
    rw [Nat.sub_sub]
  · rw [if_neg h]
    by_cases hp : pos < offset
    · simp [hp]
    · simp [hp, List.getElem?_append_left (show pos - offset < left.length by omega)]

theorem lookupTree_correct (pos offset : Nat) (bs : List UInt8) (level : Nat) (s : State) :
    Evaluates (lookupTree (int pos) offset bs level) s (.lit (.int (lookupSpec pos offset bs))) s := by
  induction level generalizing offset bs with
  | zero => exact lookup_correct pos offset bs s
  | succ level ih =>
    let left := bs.take (bs.length / 2)
    let right := bs.drop (bs.length / 2)
    let cut := offset + left.length
    change Evaluates ((Expr.binOp .le (int cut) (int pos)).ifE
      (lookupTree (int pos) cut right level) (lookupTree (int pos) offset left level)) _ _ _
    have hspec : lookupSpec pos offset bs = if cut ≤ pos then lookupSpec pos cut right
        else lookupSpec pos offset left := by
      simpa only [left, right, cut, List.take_append_drop] using lookup_append pos offset left right
    rw [hspec]
    by_cases h : cut ≤ pos
    · rw [if_pos h]
      exact .if_true (.binop (.value _ _) (.value _ _) (by simp [binOpEval, h])) (ih _ _)
    · rw [if_neg h]
      exact .if_false (.binop (.value _ _) (.value _ _) (by simp [binOpEval, h])) (ih _ _)

theorem substitute_lookupTree (pos offset : Nat) (bs : List UInt8) (level : Nat) :
    substBinder (some "pos") (.lit (.int pos)) (lookupTree (.var "pos") offset bs level) =
      lookupTree (int pos) offset bs level := by
  induction level generalizing offset bs with
  | zero => exact substitute_lookup pos offset bs
  | succ level ih =>
    simp only [lookupTree, substBinder, subst, substitute, substituteVal, int,
      beq_self_eq_true, if_true, replacementExpr]
    have l := ih offset (bs.take (bs.length / 2))
    have r := ih (offset + (bs.take (bs.length / 2)).length) (bs.drop (bs.length / 2))
    simp only [substBinder, subst, int] at l r
    rw [l, r]

def byteFunction (bs : List UInt8) : Fn :=
  {name := "artifactByte", arg := some "pos", tys := ["Int64"], ret := "Int64",
   body := lookupTree (.var "pos") 0 bs (bs.length.log2 - 3)}

def program (bs : List UInt8) : Prog := {
  fns := [byteFunction bs]
  main := .val (.lit .unit)
}

/-- The emitted function returns the indexed artifact byte or -1 past the end. -/
theorem byteFunction_correct (bs : List UInt8) (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bs).body)) (int pos)) s
      (.lit (.int ((bs[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s := by
  apply Evaluates.app (.value _ _) (.value _ _)
  change Evaluates (substBinder (some "pos") (.lit (.int pos))
    (lookupTree (.var "pos") 0 bs (bs.length.log2 - 3))) _ _ _
  rw [substitute_lookupTree]
  simpa [lookupSpec] using lookupTree_correct pos 0 bs (bs.length.log2 - 3) s

/-- The native entry point forwards the bytes to stdout in source order. -/
def emitWithTransport (bs : List UInt8) : Except (List String) String := do
  let source ← emit (program bs)
  let head :: [_] := source.splitOn "\nmain(): Unit {" | throw ["unexpected emitter entry point"]
  return head ++ "\nmain(): Unit {\n    for (i in 0.." ++ toString bs.length ++
    ") {\n        println(artifactByte(i))\n    }\n}\n"

end Cjr.Cangjie.ByteArtifact
