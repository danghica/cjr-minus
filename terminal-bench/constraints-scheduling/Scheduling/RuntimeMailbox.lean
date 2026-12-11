import Scheduling.RuntimeText
import Scheduling.Config

namespace Scheduling
open Cjr ICS

def alphaNumBody (x : Expr) : Expr :=
  .ifE (inRange 65 90 x) (.val (flag true))
    (.ifE (inRange 97 122 x) (.val (flag true)) (inRange 48 57 x))

private theorem alphanum_spec (c : Char) : c.isAlphanum =
    (scalarRange 65 90 c || scalarRange 97 122 c || scalarRange 48 57 c) := by
  simp [Char.isAlphanum, Char.isAlpha, Char.isUpper, Char.isLower, Char.isDigit,
    scalarRange, Char.toNat, UInt32.le_iff_toNat_le]

theorem alphaNum_evaluates (c : Char) (code : Code (scalar c)) (s : State) :
    Evaluates (alphaNumBody code.expr) s (flag c.isAlphanum) s := by
  have u := inRange_evaluates 65 90 c.toNat code s
  have l := inRange_evaluates 97 122 c.toNat code s
  have n := inRange_evaluates 48 57 c.toNat code s
  rw [alphanum_spec]
  cases hu : scalarRange 65 90 c
  · simp only [Bool.false_or]
    apply Evaluates.if_false (show Evaluates (inRange 65 90 code.expr) s (flag false) s from hu ▸ u)
    cases hl : scalarRange 97 122 c
    · simp only [Bool.false_or]
      exact .if_false (show Evaluates (inRange 97 122 code.expr) s (flag false) s from hl ▸ l) n
    · exact .if_true (show Evaluates (inRange 97 122 code.expr) s (flag true) s from hl ▸ l) (.value _ _)
  · exact .if_true (show Evaluates (inRange 65 90 code.expr) s (flag true) s from hu ▸ u) (.value _ _)

private def allowedAddressChar (domain : Bool) (x : Char) :=
  (x.toNat < 128 && x.isAlphanum) || if domain then x == '-' else ['-','_','+'].contains x

private def addressCharFn (domain : Bool) : Val :=
  let x := Expr.structLoad (.var "addressChar") 1
  let test := fun c => Expr.binOp .eq x (.val (scalar c))
  let more :=
    if domain then .val (flag false)
    else Expr.ifE (test '_') (.val (flag true)) (test '+')
  .recE none (some "addressChar")
    (.ifE (alphaNumBody x) (.val (flag true)) (.ifE (test '-') (.val (flag true)) more))

private theorem ascii_alphanum (c : Char) (h : c.isAlphanum = true) : c.toNat < 128 := by
  rw [alphanum_spec] at h
  simp only [scalarRange, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

private theorem addressChar_evaluates (domain : Bool) (c : Char) (context : Code (.lit .unit))
    (input : Code (scalar c)) (s : State) :
    Evaluates (.app (.val (addressCharFn domain)) (.struct [] [context.expr,input.expr])) s
      (flag (allowedAddressChar domain c)) s := by
  apply Evaluates.app (.value _ _) (.struct_cons (context.correct s) (.struct_cons (input.correct s) (.struct_nil _ _)))
  let args := literal (.struct [.lit .unit, scalar c])
  let ch := projectCode args 1 (v := scalar c) rfl
  have alnum := alphaNum_evaluates c ch s
  cases hc : c.isAlphanum with
  | true =>
    rw [show allowedAddressChar domain c = true by simp [allowedAddressChar, hc, ascii_alphanum c hc]]
    exact .if_true (hc ▸ alnum) (.value _ _)
  | false =>
    apply Evaluates.if_false (hc ▸ alnum)
    have test (a : Char) :
        Evaluates (.binOp .eq ch.expr (.val (scalar a))) s (flag (c == a)) s :=
      .binop (ch.correct s) (.value _ _) scalar_eq
    cases ha : c == '-' with
    | true =>
      rw [show allowedAddressChar domain c = true by
        have h : c = '-' := (beq_iff_eq ..).mp ha
        cases domain <;> simp [allowedAddressChar, h]]
      exact .if_true (ha ▸ test '-') (.value _ _)
    | false =>
      apply Evaluates.if_false (ha ▸ test '-')
      cases domain with
      | true =>
        rw [show allowedAddressChar true c = false by simp only [allowedAddressChar, hc, ha, Bool.and_false,
          Bool.false_or, ↓reduceIte]]
        exact .value _ _
      | false =>
        rw [show allowedAddressChar false c = (c == '_' || c == '+') by
          simp only [allowedAddressChar, hc, Bool.and_false, Bool.false_or, Bool.false_eq_true, ↓reduceIte,
            List.contains_cons, List.contains_nil, ha, Bool.or_false]]
        cases hu : c == '_' with
        | true => exact .if_true (hu ▸ test '_') (.value _ _)
        | false => exact .if_false (hu ▸ test '_') (test '+')

private def addressPart (domain : Bool) (str : String) :=
  !str.isEmpty && (if domain then !str.startsWith "-" && !str.endsWith "-" else true) &&
  str.toList.all (allowedAddressChar domain)

private def dashed (last : Bool) (xs : Expr) : Expr :=
  .binOp .eq (headOrCall (if last then reverseStreamCall xs else xs) (.val (scalar ' '))) (.val (scalar '-'))

private theorem dashed_evaluates (last : Bool) (str : String) (input : Code (textValue str)) (s : State) :
    Evaluates (dashed last input.expr) s (flag (if last then str.endsWith "-" else str.startsWith "-")) s := by
  let cs := if last then str.toList.reverse else str.toList
  let source : Code (scalars cs) :=
    ⟨if last then reverseStreamCall input.expr else input.expr, fun s => by
      cases last
      · exact input.correct s
      · exact reverseStream_evaluates scalar str.toList input s⟩
  let head : Code (scalar (cs.headD ' ')) :=
    ⟨headOrCall source.expr (.val (scalar ' ')), headOr_evaluates scalar cs ' ' source (literal (scalar ' '))⟩
  have h := Evaluates.binop (head.correct s) (Evaluates.value (scalar '-') s) (scalar_eq (a := cs.headD ' ') (b := '-'))
  have eq (cs : List Char) : (cs.headD ' ' == '-') = (cs.head? == some '-') := by cases cs <;> rfl
  cases last with
  | false => simpa only [cs, eq, string_starts_char str '-' rfl] using h
  | true => simpa only [cs, eq, ↓reduceIte, List.head?_reverse, string_ends_char str '-' rfl] using h

private def addressPartFn (domain : Bool) : Val :=
  let str := Expr.structLoad (.var "addressPart") 1
  let valid := allStreamCall (.val (addressCharFn domain)) (.val (.lit .unit)) str
  let check := if domain then .ifE (dashed false str) (.val (flag false))
      (.ifE (dashed true str) (.val (flag false)) valid)
    else valid
  .recE none (some "addressPart") (.ifE (streamEmpty str) (.val (flag false)) check)

private theorem addressPart_evaluates (domain : Bool) (str : String) (context : Code (.lit .unit))
    (input : Code (textValue str)) (s : State) :
    Evaluates (.app (.val (addressPartFn domain)) (.struct [] [context.expr,input.expr])) s
      (flag (addressPart domain str)) s := by
  apply Evaluates.app (.value _ _) (.struct_cons (context.correct s) (.struct_cons (input.correct s) (.struct_nil _ _)))
  let args := literal (.struct [.lit .unit, textValue str])
  let source := projectCode args 1 (v := textValue str) rfl
  have empty := streamEmpty_evaluates scalar str.toList source s
  have check := allStream_evaluates scalar (allowedAddressChar domain) (addressCharFn domain) (.lit .unit)
    (addressChar_evaluates domain) str.toList (literal (addressCharFn domain)) (literal (.lit .unit)) source s
  have eq : str.toList.isEmpty = str.isEmpty := by
    cases str with
    | mk cs =>
      cases cs with
      | nil => rfl
      | cons c cs =>
        have h : (String.mk (c :: cs)).endPos ≠ 0 := by
          intro eq
          have hh := congrArg String.Pos.byteIdx eq
          change String.utf8ByteSize.go cs + c.utf8Size = 0 at hh
          have := c.utf8Size_pos
          omega
        exact (beq_false_of_ne h).symm
  cases h : str.isEmpty
  · apply Evaluates.if_false ((eq.trans h) ▸ empty)
    cases domain with
    | false => simpa only [addressPart, h, Bool.not_false, Bool.true_and, Bool.false_eq_true, ↓reduceIte] using check
    | true =>
      have starts := dashed_evaluates false str source s
      have ends := dashed_evaluates true str source s
      cases st : str.startsWith "-"
      · apply Evaluates.if_false (by simpa only [Bool.false_eq_true, ↓reduceIte, st] using starts)
        cases en : str.endsWith "-"
        · simp only [addressPart, h, st, en, Bool.not_false, Bool.true_and, ↓reduceIte]
          exact .if_false (by simpa only [↓reduceIte, en] using ends) check
        · simp only [addressPart, h, st, en, Bool.not_false, Bool.not_true, Bool.true_and, Bool.false_and, ↓reduceIte]
          exact .if_true (by simpa only [↓reduceIte, en] using ends) (.value _ _)
      · simp only [addressPart, h, st, Bool.not_false, Bool.not_true, Bool.true_and, Bool.false_and, ↓reduceIte]
        exact .if_true (by simpa only [Bool.false_eq_true, ↓reduceIte, st] using starts) (.value _ _)
  · have out : addressPart domain str = false := by simp [addressPart, h]
    rw [out]
    exact .if_true ((eq.trans h) ▸ empty) (.value _ _)

private def checkPiecesCall (domain : Bool) (text : Expr) : Expr :=
  allStreamCall (.val (addressPartFn domain)) (.val (.lit .unit)) (splitTextCall (.val (scalar '.')) text)

private theorem checkPieces_evaluates (domain : Bool) (str : String) (input : Code (textValue str)) (s : State) :
    Evaluates (checkPiecesCall domain input.expr) s (flag ((str.splitOn ".").all (addressPart domain))) s := by
  let pieces : Code (textList (str.splitOn ".")) :=
    ⟨splitTextCall (.val (scalar '.')) input.expr, splitText_evaluates '.' rfl str (literal (scalar '.')) input⟩
  exact allStream_evaluates textValue (addressPart domain) (addressPartFn domain) (.lit .unit)
    (addressPart_evaluates domain) (str.splitOn ".") (literal (addressPartFn domain)) (literal (.lit .unit)) pieces s

private def splitMailboxFn : Val :=
  let pieces := Expr.var "splitMailbox"
  let tail := Expr.structLoad pieces 2
  let no := Expr.val (flag false)
  .recE none (some "splitMailbox") (.ifE (streamEmpty pieces) no
    (.ifE (streamEmpty tail) no
      (.ifE (streamEmpty (.structLoad tail 2))
        (.binOp .and (checkPiecesCall false (.structLoad pieces 1)) (checkPiecesCall true (.structLoad tail 1))) no)))

private def mailboxParts (pieces : List String) : Bool :=
  match pieces with
  | [a,b] => (a.splitOn ".").all (addressPart false) && (b.splitOn ".").all (addressPart true)
  | _ => false

private theorem splitMailbox_evaluates (pieces : List String) (input : Code (textList pieces)) (s : State) :
    Evaluates (.app (.val splitMailboxFn) input.expr) s (flag (mailboxParts pieces)) s := by
  apply Evaluates.app (.value _ _) (input.correct s)
  let state := literal (textList pieces)
  cases pieces with
  | nil => exact .if_true (streamEmpty_evaluates textValue [] state s) (.value _ _)
  | cons a tail =>
    apply Evaluates.if_false (streamEmpty_evaluates textValue (a :: tail) state s)
    let rest := projectCode state 2 (v := textList tail) rfl
    cases tail with
    | nil => exact .if_true (streamEmpty_evaluates textValue [] rest s) (.value _ _)
    | cons b tail =>
      apply Evaluates.if_false (streamEmpty_evaluates textValue (b :: tail) rest s)
      let extra := projectCode rest 2 (v := textList tail) rfl
      cases tail with
      | cons c cs => exact .if_false (streamEmpty_evaluates textValue (c :: cs) extra s) (.value _ _)
      | nil =>
        apply Evaluates.if_true (streamEmpty_evaluates textValue [] extra s)
        let localPart := projectCode state 1 (v := textValue a) rfl
        let host := projectCode rest 1 (v := textValue b) rfl
        exact .binop (checkPieces_evaluates false a localPart s) (checkPieces_evaluates true b host s) rfl

def mailboxCall (text : Expr) : Expr :=
  .app (.val splitMailboxFn) (splitTextCall (.val (scalar '@')) text)

theorem mailbox_evaluates (str : String) (text : Code (textValue str)) (s : State) :
    Evaluates (mailboxCall text.expr) s (flag (mailbox str)) s := by
  let split : Code (textList (str.splitOn "@")) :=
    ⟨splitTextCall (.val (scalar '@')) text.expr, splitText_evaluates '@' rfl str (literal (scalar '@')) text⟩
  have h := splitMailbox_evaluates (str.splitOn "@") split s
  have eq : mailboxParts (str.splitOn "@") = mailbox str := by
    unfold mailbox
    rcases str.splitOn "@" with _ | ⟨a,_ | ⟨b,_ | ⟨c,cs⟩⟩⟩
    all_goals try rfl
    simp only [mailboxParts, Id.run, Pure.pure]
    congr 1 <;> apply List.all_congr rfl <;> intro y <;>
      simp only [addressPart, Bool.and_true, Bool.false_eq_true, ↓reduceIte, Bool.and_assoc] <;> rfl
  exact eq ▸ h

end Scheduling
