import Scheduling.RuntimeMeeting
import Scheduling.StringReference

namespace Scheduling.ICS
open Cjr

private def charValue (c : Char) := num c.toNat

private def charList := streamValue charValue

private def replacementState (target : Char) (replacement tail : List Char) : Val :=
  .struct [charValue target, charList replacement, charList tail]

private def updateReplacement (target : Char) (replacement tail : List Char) (c : Char) :=
  (if c = target then replacement else [c]) ++ tail

private def replaceStepFn : Val :=
  let args := Expr.var "replaceStep"
  let state := Expr.structLoad args 0
  let target := Expr.structLoad state 0
  let replacement := Expr.structLoad state 1
  let old := Expr.structLoad state 2
  let x := Expr.structLoad args 1
  .recE none (some "replaceStep")
    (.struct [] [target,replacement,.ifE (.binOp .eq x target)
      (appendStreamCall replacement old) (streamCons x old)])

private theorem replaceStep_evaluates (target : Char) (replacement tail : List Char) (c : Char)
    (value : Code (replacementState target replacement tail)) (item : Code (charValue c)) (s : State) :
    Evaluates (.app (.val replaceStepFn) (.struct [] [value.expr,item.expr])) s
      (replacementState target replacement (updateReplacement target replacement tail c)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (value.correct s) (.struct_cons (item.correct s) (.struct_nil _ _)))
  let args := literal (.struct [replacementState target replacement tail, charValue c])
  let state := projectCode args 0 (v := replacementState target replacement tail) rfl
  let x := projectCode args 1 (v := charValue c) rfl
  let key := projectCode state 0 (v := charValue target) rfl
  let produced := projectCode state 1 (v := charList replacement) rfl
  let next := projectCode state 2 (v := charList tail) rfl
  apply Evaluates.struct_cons (key.correct s)
  apply Evaluates.struct_cons (produced.correct s)
  refine Evaluates.struct_cons ?_ (.struct_nil _ _)
  by_cases h : c = target
  · have test : binOpEval .eq (charValue c) (charValue target) = some (flag true) := by
      subst c
      simp [charValue, binOpEval]
    rw [show updateReplacement target replacement tail c = replacement ++ tail by
      simp [updateReplacement, h]]
    exact .if_true (.binop (x.correct s) (key.correct s) test)
      (appendStream_evaluates charValue replacement tail produced next s)
  · have hchars : c.toNat ≠ target.toNat := by
      intro same
      exact h (by simpa only [Char.ofNat_toNat] using congrArg Char.ofNat same)
    have hnum : (c.toNat : Int) ≠ (target.toNat : Int) := by omega
    have test : binOpEval .eq (charValue c) (charValue target) = some (flag false) := by
      simp [charValue, binOpEval, beq_false_of_ne hnum]
    simp only [updateReplacement, if_neg h]
    exact .if_false (.binop (x.correct s) (key.correct s) test)
      (streamCons_evaluates charValue x next s)

private def replaceCall (target : Char) (replacement : List Char) (text : Expr) : Expr :=
  .structLoad (foldStreamCall (.val replaceStepFn) (.val (replacementState target replacement []))
    (reverseStreamCall text)) 2

private theorem replace_evaluates (target : Char) (small : target.utf8Size = 1) (replacement : List Char)
    (str : String) (input : Code (textValue str)) (s : State) :
    Evaluates (replaceCall target replacement input.expr) s
      (textValue (str.replace (String.mk [target]) (String.mk replacement))) s := by
  rw [replace_ascii str target replacement small]
  let rev : Code (charList str.toList.reverse) :=
    ⟨reverseStreamCall input.expr, reverseStream_evaluates charValue str.toList input⟩
  have spec (cs tail : List Char) :
      cs.foldr (fun c as => updateReplacement target replacement as c) tail =
        replaceChars target replacement cs ++ tail := by
    induction cs with
    | nil => rfl
    | cons c cs ih =>
      rw [List.foldr_cons, ih]
      simp [replaceChars, updateReplacement, List.append_assoc]
  let result : Code (replacementState target replacement (replaceChars target replacement str.toList)) :=
    ⟨foldStreamCall (.val replaceStepFn) (.val (replacementState target replacement [])) rev.expr, fun s => by
      simpa only [List.foldl_reverse, spec, List.append_nil] using
        foldStream_evaluates (replacementState target replacement) charValue (updateReplacement target replacement)
          replaceStepFn (replaceStep_evaluates target replacement) [] str.toList.reverse
          (literal replaceStepFn) (literal (replacementState target replacement [])) rev s⟩
  exact (projectCode result 2 (v := charList (replaceChars target replacement str.toList)) rfl).correct s

def escapeFn : Val :=
  let text := Expr.var "escapeTitle"
  .recE none (some "escapeTitle")
    (replaceCall '\n' ['\\','n'] (replaceCall ',' ['\\',',']
      (replaceCall ';' ['\\',';'] (replaceCall '\\' ['\\','\\'] text))))

theorem escapeFn_escapes : EscapesText escapeFn := by
  intro text input s
  apply Evaluates.app (.value _ _) (input.correct s)
  let raw := literal (textValue text)
  let slash : Code (textValue (text.replace "\\" "\\\\")) :=
    ⟨replaceCall '\\' ['\\','\\'] raw.expr, replace_evaluates '\\' rfl ['\\','\\'] text raw⟩
  let semi : Code (textValue ((text.replace "\\" "\\\\").replace ";" "\\;")) :=
    ⟨replaceCall ';' ['\\',';'] slash.expr, replace_evaluates ';' rfl ['\\',';'] _ slash⟩
  let comma : Code (textValue (((text.replace "\\" "\\\\").replace ";" "\\;").replace "," "\\,")) :=
    ⟨replaceCall ',' ['\\',','] semi.expr, replace_evaluates ',' rfl ['\\',','] _ semi⟩
  exact replace_evaluates '\n' rfl ['\\','n'] _ comma s

end Scheduling.ICS
