import Scheduling.RuntimeMailbox
import Scheduling.RuntimeTransport

namespace Scheduling
open Cjr ICS

private def unitValue := Val.lit .unit

private def invert (x : Expr) : Expr := .ifE x (.val (flag false)) (.val (flag true))

private def notCode {p : Bool} (test : Code (flag p)) : Code (flag (!p)) :=
  ⟨invert test.expr, fun s => by
    cases p
    · exact .if_false (test.correct s) (.value _ _)
    · exact .if_true (test.correct s) (.value _ _)⟩

private def andCode {p q : Bool} (a : Code (flag p)) (b : Code (flag q)) : Code (flag (p && q)) :=
  op .and a b rfl

private def either (a b : Expr) : Expr := .ifE a (.val (flag true)) b

private def eitherCode {p q : Bool} (a : Code (flag p)) (b : Code (flag q)) : Code (flag (p || q)) :=
  ⟨either a.expr b.expr, fun s => by
    cases p
    · exact .if_false (a.correct s) (b.correct s)
    · exact .if_true (a.correct s) (.value _ _)⟩

private def charTest {c : Char} (x : Code (scalar c)) (d : Char) : Code (flag (c == d)) :=
  op .eq x (literal (scalar d)) scalar_eq

private def titleChar (c : Char) := (c.toNat ≥ 32 && c.toNat != 127) || c == '\n'

private def titleCharFn : Val :=
  let x := Expr.structLoad (.var "titleChar") 1
  .recE none (some "titleChar")
    (either (.binOp .and (.binOp .le (.val (num 32)) x)
      (invert (.binOp .eq x (.val (scalar '\x7F'))))) (.binOp .eq x (.val (scalar '\n'))))

private theorem titleChar_evaluates (c : Char) (context : Code unitValue) (input : Code (scalar c)) (s : State) :
    Evaluates (.app (.val titleCharFn) (.struct [] [context.expr,input.expr])) s (flag (titleChar c)) s := by
  apply Evaluates.app (.value _ _) (.struct_cons (context.correct s) (.struct_cons (input.correct s) (.struct_nil _ _)))
  let args := literal (.struct [unitValue, scalar c])
  let x := projectCode args 1 (v := scalar c) rfl
  let low : Code (flag (decide (32 ≤ c.toNat))) :=
    ⟨.binOp .le (.val (num 32)) x.expr, fun s => by
      have eq : ((32 : Int) ≤ c.toNat) = (32 ≤ c.toNat) := propext (by omega)
      simpa only [eq] using (leq (literal (num 32)) x).correct s⟩
  let printable := andCode low (notCode (charTest x '\x7F'))
  let nl := charTest x '\n'
  have eq : (c == '\x7F') = (c.toNat == 127) := by
    by_cases h : c = '\x7F'
    · subst c; rfl
    · have hn : c.toNat ≠ 127 := by
        intro eq
        exact h (by simpa only [Char.ofNat_toNat] using congrArg Char.ofNat eq)
      simp only [beq_false_of_ne h, beq_false_of_ne hn]
  simpa only [titleChar, eq] using (eitherCode printable nl).correct s

private def uidChar (c : Char) := c.toNat < 128 && (c.isAlphanum || ['-','@','.'].contains c)

private def uidCharFn : Val :=
  let x := Expr.structLoad (.var "uidChar") 1
  let test := fun c => Expr.binOp .eq x (.val (scalar c))
  .recE none (some "uidChar")
    (.binOp .and (.binOp .le x (.val (num 127)))
      (either (alphaNumBody x) (either (test '-') (either (test '@') (test '.')))))

private theorem uidChar_evaluates (c : Char) (context : Code unitValue) (input : Code (scalar c)) (s : State) :
    Evaluates (.app (.val uidCharFn) (.struct [] [context.expr,input.expr])) s (flag (uidChar c)) s := by
  apply Evaluates.app (.value _ _) (.struct_cons (context.correct s) (.struct_cons (input.correct s) (.struct_nil _ _)))
  let args := literal (.struct [unitValue, scalar c])
  let x := projectCode args 1 (v := scalar c) rfl
  let ascii : Code (flag (decide (c.toNat < 128))) :=
    ⟨.binOp .le x.expr (.val (num 127)), fun s => by
      have h : ((c.toNat : Int) ≤ 127) = (c.toNat < 128) := propext (by omega)
      simpa only [h] using (leq x (literal (num 127))).correct s⟩
  let alpha : Code (flag c.isAlphanum) := ⟨alphaNumBody x.expr, alphaNum_evaluates c x⟩
  simpa only [uidChar, List.contains_cons, List.contains_nil, Bool.or_false] using
    (andCode ascii (eitherCode alpha (eitherCode (charTest x '-') (eitherCode (charTest x '@') (charTest x '.'))))).correct s

private def emptyText (str : String) (code : Code (textValue str)) : Code (flag str.isEmpty) :=
  ⟨streamEmpty code.expr, fun s => by
    have h := streamEmpty_evaluates scalar str.toList code s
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
    exact eq ▸ h⟩

private def validEnvelopeFn : Val :=
  let env := Expr.var "validEnvelope"
  let title := Expr.structLoad env 0
  let organizer := Expr.structLoad env 1
  let uid := Expr.structLoad env 2
  let both := Expr.binOp .and
  .recE none (some "validEnvelope")
    (both (both (both (both (mailboxCall organizer) (invert (streamEmpty title)))
      (allStreamCall (.val titleCharFn) (.val unitValue) title)) (invert (streamEmpty uid)))
      (allStreamCall (.val uidCharFn) (.val unitValue) uid))

private theorem validEnvelope_evaluates (env : Envelope) (input : Code (envelopeValue env)) (s : State) :
    Evaluates (.app (.val validEnvelopeFn) input.expr) s (flag env.valid) s := by
  apply Evaluates.app (.value _ _) (input.correct s)
  let source := literal (envelopeValue env)
  let title := projectCode source 0 (v := textValue env.title) rfl
  let organizer := projectCode source 1 (v := textValue env.organizer) rfl
  let uid := projectCode source 2 (v := textValue env.uid) rfl
  let box : Code (flag (mailbox env.organizer)) := ⟨mailboxCall organizer.expr, mailbox_evaluates env.organizer organizer⟩
  let titleCheck : Code (flag (env.title.toList.all titleChar)) :=
    ⟨allStreamCall (.val titleCharFn) (.val unitValue) title.expr,
      allStream_evaluates scalar titleChar titleCharFn unitValue titleChar_evaluates env.title.toList
        (literal titleCharFn) (literal unitValue) title⟩
  let uidCheck : Code (flag (env.uid.toList.all uidChar)) :=
    ⟨allStreamCall (.val uidCharFn) (.val unitValue) uid.expr,
      allStream_evaluates scalar uidChar uidCharFn unitValue uidChar_evaluates env.uid.toList
        (literal uidCharFn) (literal unitValue) uid⟩
  exact (andCode (andCode (andCode (andCode box (notCode (emptyText env.title title))) titleCheck)
    (notCode (emptyText env.uid uid))) uidCheck).correct s

private def lowerAddressFn : Val :=
  let args := Expr.var "lowerAddress"
  .recE none (some "lowerAddress")
    (streamCons (textCaseCall false (.structLoad args 1)) (.structLoad args 0))

private theorem lowerAddress_evaluates (seen : List String) (str : String) (acc : Code (textList seen))
    (item : Code (textValue str)) (s : State) :
    Evaluates (.app (.val lowerAddressFn) (.struct [] [acc.expr,item.expr])) s
      (textList (str.toLower :: seen)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (acc.correct s) (.struct_cons (item.correct s) (.struct_nil _ _)))
  let args := literal (.struct [textList seen,textValue str])
  let prior := projectCode args 0 (v := textList seen) rfl
  let value := projectCode args 1 (v := textValue str) rfl
  exact streamCons_evaluates textValue ⟨textCaseCall false value.expr, textCase_evaluates false str value⟩ prior s

private def lowerAddressesCall (xs : Expr) : Expr :=
  foldStreamCall (.val lowerAddressFn) (.val emptyStream) (reverseStreamCall xs)

private theorem lowerAddresses_evaluates (xs : List String) (source : Code (textList xs)) (s : State) :
    Evaluates (lowerAddressesCall source.expr) s (textList (xs.map String.toLower)) s := by
  let rev : Code (textList xs.reverse) :=
    ⟨reverseStreamCall source.expr, reverseStream_evaluates textValue xs source⟩
  have h (xs : List String) : xs.foldr (fun b as => b.toLower :: as) [] = xs.map String.toLower := by
    induction xs with
    | nil => rfl
    | cons a xs ih => simp [ih]
  simpa only [List.foldl_reverse, h] using foldStream_evaluates textList textValue
    (fun a b => b.toLower :: a) lowerAddressFn lowerAddress_evaluates [] xs.reverse
      (literal lowerAddressFn) (literal emptyStream) rev s

private def differentAddressFn : Val :=
  let args := Expr.var "differentAddress"
  .recE none (some "differentAddress")
    (invert (equalNumbersCall (.structLoad args 1) (.structLoad args 0)))

private theorem differentAddress_evaluates (a b : String) (key : Code (textValue a)) (value : Code (textValue b))
    (s : State) :
    Evaluates (.app (.val differentAddressFn) (.struct [] [key.expr,value.expr])) s (flag (b != a)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (key.correct s) (.struct_cons (value.correct s) (.struct_nil _ _)))
  let args := literal (.struct [textValue a,textValue b])
  let k := projectCode args 0 (v := textValue a) rfl
  let v := projectCode args 1 (v := textValue b) rfl
  exact (notCode ⟨equalNumbersCall v.expr k.expr, strings_equal_evaluates b a v k⟩).correct s

private def nodupAddressesFn : Val :=
  let xs := Expr.var "addressesToCheck"
  let head := Expr.structLoad xs 1
  let tail := Expr.structLoad xs 2
  .recE (some "nodupAddresses") (some "addressesToCheck")
    (.ifE (streamEmpty xs) (.val (flag true))
      (.ifE (allStreamCall (.val differentAddressFn) head tail)
        (.app (.var "nodupAddresses") tail) (.val (flag false))))

private def nodupAddressesCall (xs : Expr) : Expr := .app (.val nodupAddressesFn) xs

private theorem nodupAddresses_evaluates (xs : List String) (source : Code (textList xs)) (s : State) :
    Evaluates (nodupAddressesCall source.expr) s (flag (decide xs.Nodup)) s := by
  induction xs with
  | nil =>
    apply Evaluates.app (.value _ _) (source.correct s)
    exact .if_true (streamEmpty_evaluates textValue [] (literal (textList [])) s) (.value _ _)
  | cons x xs ih =>
    apply Evaluates.app (.value _ _) (source.correct s)
    let input := literal (textList (x :: xs))
    let head := projectCode input 1 (v := textValue x) rfl
    let rest := projectCode input 2 (v := textList xs) rfl
    apply Evaluates.if_false (streamEmpty_evaluates textValue (x :: xs) input s)
    have h := allStream_evaluates textValue (· != x) differentAddressFn (textValue x)
      (differentAddress_evaluates x) xs (literal differentAddressFn) head rest s
    have same : xs.all (· != x) = decide (x ∉ xs) := by
      apply Bool.eq_iff_iff.mpr
      simp [List.all_eq_true]
      grind
    rw [same] at h
    by_cases member : x ∈ xs
    · simp only [List.nodup_cons, member, not_true_eq_false, false_and, decide_false]
      exact .if_false (by simpa only [member, not_true_eq_false, decide_false] using h) (.value _ _)
    · simp only [List.nodup_cons, member, not_false_eq_true, true_and]
      exact .if_true (by simpa only [member, not_false_eq_true, decide_true] using h) (ih rest)

private def mailboxStepFn : Val :=
  .recE none (some "mailboxStep") (mailboxCall (.structLoad (.var "mailboxStep") 1))

private theorem mailboxStep_evaluates (str : String) (context : Code unitValue) (text : Code (textValue str))
    (s : State) :
    Evaluates (.app (.val mailboxStepFn) (.struct [] [context.expr,text.expr])) s (flag (mailbox str)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (context.correct s) (.struct_cons (text.correct s) (.struct_nil _ _)))
  let args := literal (.struct [unitValue,textValue str])
  exact mailbox_evaluates str (projectCode args 1 rfl) s

private def validateAddressesFn : Val :=
  let xs := Expr.var "validateAddresses"
  .recE none (some "validateAddresses")
    (.binOp .and (nodupAddressesCall (lowerAddressesCall xs))
      (allStreamCall (.val mailboxStepFn) (.val unitValue) xs))

private theorem validateAddresses_evaluates (ps : List Attendee)
    (input : Code (textList (ps.map Attendee.email))) (s : State) :
    Evaluates (.app (.val validateAddressesFn) input.expr) s
      (flag (decide ((ps.map (·.email.toLower)).Nodup) && ps.all (mailbox ·.email))) s := by
  apply Evaluates.app (.value _ _) (input.correct s)
  let addresses := literal (textList (ps.map Attendee.email))
  let lower : Code (textList ((ps.map Attendee.email).map String.toLower)) :=
    ⟨lowerAddressesCall addresses.expr, lowerAddresses_evaluates (ps.map Attendee.email) addresses⟩
  have check := allStream_evaluates textValue mailbox mailboxStepFn unitValue mailboxStep_evaluates
    (ps.map Attendee.email) (literal mailboxStepFn) (literal unitValue) addresses s
  have nodup := nodupAddresses_evaluates ((ps.map Attendee.email).map String.toLower) lower s
  simpa only [List.map_map, List.all_map, Function.comp_def] using Evaluates.binop nodup check
    (show binOpEval .and (flag _) (flag _) = some (flag (_ && _)) from rfl)

private def strictlyBelow (a b : Expr) : Expr := invert (.binOp .le b a)

private def ltCode {a b : Nat} (x : Code (num a)) (y : Code (num b)) : Code (flag (decide (a < b))) :=
  ⟨strictlyBelow x.expr y.expr, fun s => by
    have h := (notCode (leq y x)).correct s
    have eq : (!decide ((b : Int) ≤ a)) = decide (a < b) := by
      apply Bool.eq_iff_iff.mpr
      simp
    exact eq ▸ h⟩

def validateRequestFn : Val :=
  let args := Expr.var "validateRequest"
  let q := Expr.structLoad args 0
  let people := Expr.structLoad q 4
  let env := Expr.structLoad args 1
  let length := Expr.structLoad q 2
  let bounds := Expr.binOp .and (strictlyBelow (.val (num 0)) length)
    (strictlyBelow (.structLoad q 0) (.structLoad q 1))
  .recE none (some "validateRequest")
    (.binOp .and (.binOp .and (.binOp .and (.app (.val validEnvelopeFn) env) (invert (streamEmpty people)))
      (.app (.val validateAddressesFn) (addressesCall people))) bounds)

theorem validateRequest_evaluates (q : Request) (env : Envelope)
    (request : Code (requestValue q)) (envelope : Code (envelopeValue env)) (s : State) :
    Evaluates (.app (.val validateRequestFn) (.struct [] [request.expr,envelope.expr])) s (flag (admissible q env)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (request.correct s) (.struct_cons (envelope.correct s) (.struct_nil _ _)))
  let args := literal (.struct [requestValue q, envelopeValue env])
  let req := projectCode args 0 (v := requestValue q) rfl
  let metadata := projectCode args 1 (v := envelopeValue env) rfl
  let attendees := projectCode req 4 (v := rosterValue q.attendees) rfl
  let people : Code (textList (q.attendees.map Attendee.email)) :=
    ⟨addressesCall attendees.expr, addresses_evaluates q.attendees attendees⟩
  let validEnv : Code (flag env.valid) := ⟨.app (.val validEnvelopeFn) metadata.expr, validEnvelope_evaluates env metadata⟩
  let empty : Code (flag q.attendees.isEmpty) :=
    ⟨streamEmpty attendees.expr, streamEmpty_evaluates attendeeValue q.attendees attendees⟩
  let addresses : Code (flag (decide ((q.attendees.map (·.email.toLower)).Nodup) && q.attendees.all (mailbox ·.email))) :=
    ⟨.app (.val validateAddressesFn) people.expr, validateAddresses_evaluates q.attendees people⟩
  let first := projectCode req 0 (v := num q.firstMinute) rfl
  let last := projectCode req 1 (v := num q.endMinute) rfl
  let duration := projectCode req 2 (v := num q.duration) rfl
  let bounds := andCode (ltCode (literal (num 0)) duration) (ltCode first last)
  simpa only [admissible, Bool.and_assoc] using
    (andCode (andCode (andCode validEnv (notCode empty)) addresses) bounds).correct s

end Scheduling
