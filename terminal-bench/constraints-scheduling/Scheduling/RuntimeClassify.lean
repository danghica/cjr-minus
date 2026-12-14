import Scheduling.RuntimeMailbox
import Scheduling.RuntimeTimestamp
import Scheduling.RuntimeEncode
import Scheduling.RuntimeUTF8

namespace Scheduling.ICS
open Cjr

def ClassifiesProperty (classifier : Val) : Prop :=
  ∀ (name : String) (params : List String) (value : String) (key : Code (textValue name))
    (parameters : Code (textList params)) (contents : Code (textValue value)) (s : State),
    Evaluates (.app (.val classifier) (.struct [] [key.expr,parameters.expr,contents.expr])) s
      (calendarResult tokenValue (classifyProperty UTC.read name params value)) s

private def propertyChar (c : Char) := c.isAlphanum || c == '-'

private def propertyCharFn : Val :=
  let x := Expr.structLoad (.var "propertyChar") 1
  .recE none (some "propertyChar") (.ifE (alphaNumBody x) (.val (flag true)) (.binOp .eq x (.val (scalar '-'))))

private theorem propertyChar_evaluates (c : Char) (context : Code (.lit .unit)) (value : Code (scalar c)) (s : State) :
    Evaluates (.app (.val propertyCharFn) (.struct [] [context.expr,value.expr])) s (flag (propertyChar c)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (context.correct s) (.struct_cons (value.correct s) (.struct_nil _ _)))
  let args := literal (.struct [.lit .unit,scalar c])
  let x := projectCode args 1 rfl
  have alpha := alphaNum_evaluates c x s
  cases h : c.isAlphanum
  · have dc : binOpEval .eq (scalar c) (scalar '-') = some (flag (c == '-')) := scalar_eq
    rw [show propertyChar c = (c == '-') by simp [propertyChar,h]]
    exact .if_false (h ▸ alpha) (.binop (x.correct s) (.value _ _) dc)
  · rw [show propertyChar c = true by simp [propertyChar,h]]
    exact .if_true (h ▸ alpha) (.value _ _)

private def missingName := "missing property name"
private def invalidName := "invalid property name"
private def emptyContent := "empty content line"
private def missingColon := "missing colon on content line"

private def propertyParts (fields : List String) (value : String) : Except String Token :=
  match fields with
  | [] => .error missingName
  | name :: params =>
    if !name.isEmpty && name.toList.all propertyChar then classifyProperty UTC.read name params value
    else .error invalidName

private def propertyPartsFn : Val :=
  let args := Expr.var "propertyParts"
  let fields := Expr.structLoad args 1
  let name := Expr.structLoad fields 1
  let parameters := Expr.structLoad fields 2
  let value := Expr.structLoad args 2
  let result := Expr.app (.structLoad args 0) (.struct [] [name,parameters,value])
  let invalid := Expr.val (calendarResult tokenValue (.error invalidName))
  .recE none (some "propertyParts")
    (.ifE (streamEmpty fields) (.val (calendarResult tokenValue (.error missingName)))
      (.ifE (streamEmpty name) invalid
        (.ifE (allStreamCall (.val propertyCharFn) (.val (.lit .unit)) name) result invalid)))

private theorem propertyParts_evaluates (classifier : Val) (correct : ClassifiesProperty classifier)
    (fields : List String) (value : String) (callback : Code classifier)
    (source : Code (textList fields)) (contents : Code (textValue value)) (s : State) :
    Evaluates (.app (.val propertyPartsFn) (.struct [] [callback.expr,source.expr,contents.expr])) s
      (calendarResult tokenValue (propertyParts fields value)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (callback.correct s) (.struct_cons (source.correct s) (.struct_cons (contents.correct s) (.struct_nil _ _))))
  let args := literal (.struct [classifier,textList fields,textValue value])
  let fieldCodes := projectCode args 1 (v := textList fields) rfl
  let v := projectCode args 2 (v := textValue value) rfl
  let fn := projectCode args 0 (v := classifier) rfl
  cases fields with
  | nil => exact .if_true (streamEmpty_evaluates textValue [] fieldCodes s) (.value _ _)
  | cons name params =>
    apply Evaluates.if_false (streamEmpty_evaluates textValue (name :: params) fieldCodes s)
    let key := projectCode fieldCodes 1 (v := textValue name) rfl
    let parameters := projectCode fieldCodes 2 (v := textList params) rfl
    have same : name.toList.isEmpty = name.isEmpty := by
      cases name with
      | mk chars =>
        cases chars with
        | nil => rfl
        | cons c cs =>
          have h : (String.mk (c :: cs)).endPos ≠ 0 := by
            intro eq
            have h := congrArg String.Pos.byteIdx eq
            change String.utf8ByteSize.go cs + c.utf8Size = 0 at h
            have := c.utf8Size_pos
            omega
          exact (beq_false_of_ne h).symm
    have empty := streamEmpty_evaluates scalar name.toList key s
    cases h : name.isEmpty
    · apply Evaluates.if_false ((same.trans h) ▸ empty)
      have cond := allStream_evaluates scalar propertyChar propertyCharFn (.lit .unit)
        propertyChar_evaluates name.toList (literal propertyCharFn) (literal (.lit .unit)) key s
      cases good : name.toList.all propertyChar
      · rw [show propertyParts (name :: params) value = .error invalidName by
          simp only [propertyParts, h, good, Bool.not_false, Bool.true_and, Bool.false_eq_true, ↓reduceIte]]
        exact .if_false (good ▸ cond) (.value _ _)
      · rw [show propertyParts (name :: params) value = classifyProperty UTC.read name params value by
          simp only [propertyParts, h, good, Bool.not_false, Bool.true_and, ↓reduceIte]]
        exact .if_true (good ▸ cond) (steps_trans (steps_under (.appL _) (fn.correct s)) (correct name params value key parameters v s))
    · rw [show propertyParts (name :: params) value = .error invalidName by simp [propertyParts, h]]
      exact .if_true ((same.trans h) ▸ empty) (.value _ _)

private def contentLineParts (parts : List String) : Except String Token :=
  match parts with
  | [] => .error emptyContent
  | top :: rest =>
    if rest.isEmpty then .error missingColon
    else propertyParts (top.toUpper.splitOn ";") (":".intercalate rest)

private def contentLineFn : Val :=
  let args := Expr.var "contentLine"
  let parts := Expr.structLoad args 1
  let top := Expr.structLoad parts 1
  let rest := Expr.structLoad parts 2
  .recE none (some "contentLine")
    (.ifE (streamEmpty parts) (.val (calendarResult tokenValue (.error emptyContent)))
      (.ifE (streamEmpty rest) (.val (calendarResult tokenValue (.error missingColon)))
        (.app (.val propertyPartsFn) (.struct []
          [.structLoad args 0, splitTextCall (.val (scalar ';')) (textCaseCall true top),
           intercalateCall (.val (textValue ":")) rest]))))

private theorem contentLine_evaluates (classifier : Val) (correct : ClassifiesProperty classifier)
    (parts : List String) (fn : Code classifier) (source : Code (textList parts)) (s : State) :
    Evaluates (.app (.val contentLineFn) (.struct [] [fn.expr,source.expr])) s
      (calendarResult tokenValue (contentLineParts parts)) s := by
  apply Evaluates.app (.value _ _) (.struct_cons (fn.correct s) (.struct_cons (source.correct s) (.struct_nil _ _)))
  let args := literal (.struct [classifier,textList parts])
  let classifierCode := projectCode args 0 (v := classifier) rfl
  let input := projectCode args 1 (v := textList parts) rfl
  cases parts with
  | nil => exact .if_true (streamEmpty_evaluates textValue [] input s) (.value _ _)
  | cons top rest =>
    apply Evaluates.if_false (streamEmpty_evaluates textValue (top :: rest) input s)
    let tail := projectCode input 2 (v := textList rest) rfl
    cases rest with
    | nil => exact .if_true (streamEmpty_evaluates textValue [] tail s) (.value _ _)
    | cons p ps =>
      apply Evaluates.if_false (streamEmpty_evaluates textValue (p :: ps) tail s)
      let head := projectCode input 1 (v := textValue top) rfl
      let upper : Code (textValue top.toUpper) := ⟨textCaseCall true head.expr, textCase_evaluates true top head⟩
      let fields : Code (textList (top.toUpper.splitOn ";")) :=
        ⟨splitTextCall (.val (scalar ';')) upper.expr, splitText_evaluates ';' rfl top.toUpper (literal (scalar ';')) upper⟩
      let value : Code (textValue (":".intercalate (p :: ps))) :=
        ⟨intercalateCall (.val (textValue ":")) tail.expr, intercalate_evaluates ":" (p :: ps) (literal (textValue ":")) tail⟩
      exact propertyParts_evaluates classifier correct _ _ classifierCode fields value s

def classifyTextCall (classifier text : Expr) : Expr :=
  .app (.val contentLineFn) (.struct [] [classifier, splitTextCall (.val (scalar ':')) text])

theorem classifyText_evaluates (classifier : Val) (correct : ClassifiesProperty classifier)
    (str : String) (fn : Code classifier) (text : Code (textValue str)) (s : State) :
    Evaluates (classifyTextCall fn.expr text.expr) s (calendarResult tokenValue (classifyLineWith UTC.read str)) s := by
  let input : Code (textList (str.splitOn ":")) :=
    ⟨splitTextCall (.val (scalar ':')) text.expr, splitText_evaluates ':' rfl str (literal (scalar ':')) text⟩
  have eq : contentLineParts (str.splitOn ":") = classifyLineWith UTC.read str := by
    unfold classifyLineWith
    cases str.splitOn ":" with
    | nil => rfl
    | cons top rest =>
      cases top.toUpper.splitOn ";" <;> rfl
  exact eq ▸ contentLine_evaluates classifier correct _ fn input s

private def stringIs (str : Expr) (candidate : String) : Expr :=
  equalNumbersCall str (.val (textValue candidate))

private def matchValue (value : Expr) : List String → Expr
  | [] => .val (flag false)
  | v :: vs => .ifE (stringIs value v) (.val (flag true)) (matchValue value vs)

private theorem matchValue_evaluates (text : String) (input : Code (textValue text)) (vs : List String) (s : State) :
    Evaluates (matchValue input.expr vs) s (flag (vs.contains text)) s := by
  induction vs with
  | nil => exact .value _ _
  | cons v vs ih =>
    have test := strings_equal_evaluates text v input (literal (textValue v)) s
    cases hw : text == v
    · simp only [List.contains_cons, hw, Bool.false_or]
      exact .if_false (hw ▸ test) ih
    · simp only [List.contains_cons, hw, Bool.true_or]
      exact .if_true (hw ▸ test) (.value _ _)

private inductive PropertyRule
  | component (opening : Bool)
  | time (starts : Bool)
  | checked (uppercase : Bool) (allowed : List String) (err : String)
  | reject (name : String)
  | ignore

private def propertyRules : List (String × PropertyRule) :=
  [("BEGIN",.component true), ("END",.component false),
   ("DTSTART",.time true), ("DTEND",.time false),
   ("VERSION",.checked false ["2.0"] "unsupported calendar version"),
   ("METHOD",.checked true ["PUBLISH","REQUEST"] "unsupported calendar method"),
   ("CALSCALE",.checked true ["GREGORIAN"] "unsupported calendar scale"),
   ("RRULE",.reject "RRULE"), ("RDATE",.reject "RDATE"), ("EXDATE",.reject "EXDATE"),
   ("EXRULE",.reject "EXRULE"), ("RECURRENCE-ID",.reject "RECURRENCE-ID"),
   ("DURATION",.reject "DURATION"), ("TZID",.reject "TZID"), ("FREEBUSY",.reject "FREEBUSY"),
   ("TRANSP",.checked true ["OPAQUE"] "unsupported transparency"),
   ("STATUS",.checked true ["CONFIRMED"] "unsupported event status")]

private def propertyRule : String → List (String × PropertyRule) → PropertyRule
  | _, [] => .ignore
  | name, (prop, action) :: rest => if name == prop then action else propertyRule name rest

private def timeProperty (starts : Bool) := if starts then "DTSTART" else "DTEND"

private def timeResult (starts : Bool) : Option Nat → Except String Token
  | none => .error s!"expected a valid UTC timestamp for {timeProperty starts}"
  | some t => .ok (if starts then .start t else .stop t)

private def actionResult (rule : PropertyRule) (params : List String) (value : String) : Except String Token :=
  match rule with
  | .component opening =>
    if params.isEmpty then component opening value else .error "unexpected component parameter"
  | .time starts =>
    if params.isEmpty || params == ["VALUE=DATE-TIME"] then
      timeResult starts (UTC.read (utf8 value))
    else .error s!"unsupported {timeProperty starts} parameters"
  | .checked upper allowed err =>
    if allowed.contains (if upper then value.toUpper else value) then .ok .metadata else .error err
  | .reject name => .error s!"unsupported scheduling property {name}"
  | .ignore => .ok .metadata

private theorem actionResult_spec (name : String) (params : List String) (value : String) :
    actionResult (propertyRule name propertyRules) params value = classifyProperty UTC.read name params value := by
  unfold classifyProperty
  split <;> simp_all [propertyRule, propertyRules, actionResult, timeProperty]
  all_goals try rfl
  all_goals split <;> try rfl
  all_goals cases UTC.read (utf8 value) <;> rfl

private def tokenLiteral (tok : Token) := Expr.val (calendarResult tokenValue (.ok tok))
private def tokenFailure (reason : String) := Expr.val (calendarResult tokenValue (.error reason))

private def componentFailure (value : Expr) : Expr :=
  .struct [] [.val (num 1), appendTextCall (.val (textValue "unsupported component ")) value]

private def componentBody (opening : Bool) (value : Expr) : Expr :=
  let upper := textCaseCall true value
  .ifE (stringIs upper "VCALENDAR") (tokenLiteral (if opening then .beginCalendar else .endCalendar))
    (.ifE (stringIs upper "VEVENT") (tokenLiteral (if opening then .beginEvent else .endEvent)) (componentFailure value))

private theorem componentBody_evaluates (opening : Bool) (value : String) (original : Code (textValue value))
    (s : State) :
    Evaluates (componentBody opening original.expr) s (calendarResult tokenValue (component opening value)) s := by
  let upper : Code (textValue value.toUpper) := ⟨textCaseCall true original.expr, textCase_evaluates true value original⟩
  have cal := strings_equal_evaluates value.toUpper "VCALENDAR" upper (literal (textValue "VCALENDAR")) s
  have event := strings_equal_evaluates value.toUpper "VEVENT" upper (literal (textValue "VEVENT")) s
  unfold component
  split
  · rename_i eq
    exact .if_true (by simpa only [eq, beq_self_eq_true] using cal) (.value _ _)
  · rename_i eq
    have h : value.toUpper ≠ "VCALENDAR" := by simp [eq]
    exact .if_false (by simpa only [beq_false_of_ne h] using cal)
      (.if_true (by simpa only [eq, beq_self_eq_true] using event) (.value _ _))
  · rename_i _ hcal hev
    apply Evaluates.if_false (by simpa only [beq_false_of_ne (show value.toUpper ≠ "VCALENDAR" from hcal)] using cal)
    apply Evaluates.if_false (by simpa only [beq_false_of_ne (show value.toUpper ≠ "VEVENT" from hev)] using event)
    exact .struct_cons (.value _ _) (.struct_cons
      (appendText_evaluates "unsupported component " value (literal (textValue "unsupported component ")) original s)
      (.struct_nil _ _))

private def timeParamsBody (params : Expr) : Expr :=
  .ifE (streamEmpty params) (.val (flag true))
    (.ifE (streamEmpty (.structLoad params 2)) (stringIs (.structLoad params 1) "VALUE=DATE-TIME") (.val (flag false)))

private theorem timeParams_evaluates (ps : List String) (params : Code (textList ps)) (s : State) :
    Evaluates (timeParamsBody params.expr) s (flag (ps.isEmpty || ps == ["VALUE=DATE-TIME"])) s := by
  cases ps with
  | nil => exact .if_true (streamEmpty_evaluates textValue [] params s) (.value _ _)
  | cons p ps =>
    apply Evaluates.if_false (streamEmpty_evaluates textValue (p :: ps) params s)
    let v := projectCode params 1 (v := textValue p) rfl
    let tail := projectCode params 2 (v := textList ps) rfl
    cases ps with
    | nil =>
      apply Evaluates.if_true (streamEmpty_evaluates textValue [] tail s)
      simpa using strings_equal_evaluates p "VALUE=DATE-TIME" v (literal (textValue "VALUE=DATE-TIME")) s
    | cons a as =>
      have h : (p :: a :: as == ["VALUE=DATE-TIME"]) = false := by simp
      rw [show ((p :: a :: as).isEmpty || p :: a :: as == ["VALUE=DATE-TIME"]) = false from h]
      exact .if_false (streamEmpty_evaluates textValue (a :: as) tail s) (.value _ _)

private def timeResultFn (starts : Bool) : Val :=
  let x := Expr.var "dateToken"
  .recE none (some "dateToken")
    (.ifE (.binOp .le (.val (num 0)) x)
      (okResult (.struct [] [.val (num (if starts then 4 else 5)),x]))
      (tokenFailure s!"expected a valid UTC timestamp for {timeProperty starts}"))

private theorem timeResult_evaluates (starts : Bool) (t : Option Nat) (time : Code (tag t)) (s : State) :
    Evaluates (.app (.val (timeResultFn starts)) time.expr) s
      (calendarResult tokenValue (timeResult starts t)) s := by
  cases starts <;> cases t with
  | none =>
    apply Evaluates.app (.value _ _) (time.correct s)
    exact .if_false (.binop (.value _ _) (.value _ _) rfl) (.value _ _)
  | some t =>
    apply Evaluates.app (.value _ _) (time.correct s)
    have h : binOpEval .le (num 0) (num t) = some (flag true) := by simp [binOpEval]
    exact .if_true (.binop (.value _ _) (.value _ _) h)
      (.struct_cons (.value _ _) (.struct_cons (.struct_cons (.value _ _)
        (.struct_cons (.value _ _) (.struct_nil _ _))) (.struct_nil _ _)))

private def lowerProperty (rule : PropertyRule) (params value years : Expr) : Expr :=
  match rule with
  | .component opening => .ifE (streamEmpty params) (componentBody opening value)
    (tokenFailure "unexpected component parameter")
  | .time starts => .ifE (timeParamsBody params)
    (.app (.val (timeResultFn starts)) (timestampCall (utf8Call value (.val emptyStream)) years))
    (tokenFailure s!"unsupported {timeProperty starts} parameters")
  | .checked upper allowed err =>
    .ifE (matchValue (if upper then textCaseCall true value else value) allowed)
      (tokenLiteral .metadata) (tokenFailure err)
  | .reject name => tokenFailure s!"unsupported scheduling property {name}"
  | .ignore => tokenLiteral .metadata

private theorem lowerProperty_evaluates (rule : PropertyRule) (ps : List String) (value : String)
    (parameters : Code (textList ps)) (text : Code (textValue value)) (years : Code (UTC.natList UTC.years))
    (s : State) :
    Evaluates (lowerProperty rule parameters.expr text.expr years.expr) s
      (calendarResult tokenValue (actionResult rule ps value)) s := by
  cases rule with
  | ignore => exact .value _ _
  | reject => exact .value _ _
  | component opening =>
    have h := streamEmpty_evaluates textValue ps parameters s
    cases hp : ps.isEmpty
    · simp only [actionResult, hp, Bool.false_eq_true, ↓reduceIte]
      exact .if_false (hp ▸ h) (.value _ _)
    · simp only [actionResult, hp, ↓reduceIte]
      exact .if_true (hp ▸ h) (componentBody_evaluates opening value text s)
  | time starts =>
    have h := timeParams_evaluates ps parameters s
    cases hp : ps.isEmpty || ps == ["VALUE=DATE-TIME"]
    · simp only [actionResult, hp, Bool.false_eq_true, ↓reduceIte]
      exact .if_false (hp ▸ h) (.value _ _)
    · simp only [actionResult, hp, ↓reduceIte]
      apply Evaluates.if_true (hp ▸ h)
      let wire : Code (byteStream (utf8 value)) :=
        ⟨utf8Call text.expr (.val emptyStream), fun s => by
          simpa only [List.append_nil] using utf8_evaluates value [] text (literal emptyStream) s⟩
      let time : Code (tag (UTC.read (utf8 value))) :=
        ⟨timestampCall wire.expr years.expr, timestamp_evaluates (utf8 value) wire years⟩
      exact timeResult_evaluates starts _ time s
  | checked upper allowed err =>
    let x : Code (textValue (if upper then value.toUpper else value)) :=
      ⟨if upper then textCaseCall true text.expr else text.expr, fun s => by
        cases upper
        · exact text.correct s
        · exact textCase_evaluates true value text s⟩
    have h := matchValue_evaluates (if upper then value.toUpper else value) x allowed s
    cases ht : allowed.contains (if upper then value.toUpper else value)
    · simp only [actionResult, ht, Bool.false_eq_true, ↓reduceIte]
      exact .if_false (by simpa only [ht] using h) (.value _ _)
    · simp only [actionResult, ht, ↓reduceIte]
      exact .if_true (by simpa only [ht] using h) (.value _ _)

private def lowerProperties (name params value years : Expr) : List (String × PropertyRule) → Expr
  | [] => tokenLiteral .metadata
  | (key,rule) :: rest =>
    .ifE (stringIs name key) (lowerProperty rule params value years) (lowerProperties name params value years rest)

private theorem lowerProperties_evaluates (name : String) (ps : List String) (value : String) (table : List (String × PropertyRule))
    (key : Code (textValue name)) (parameters : Code (textList ps)) (text : Code (textValue value))
    (years : Code (UTC.natList UTC.years)) (s : State) :
    Evaluates (lowerProperties key.expr parameters.expr text.expr years.expr table) s
      (calendarResult tokenValue (actionResult (propertyRule name table) ps value)) s := by
  induction table with
  | nil => exact .value _ _
  | cons row rest ih =>
    obtain ⟨candidate,rule⟩ := row
    have test := strings_equal_evaluates name candidate key (literal (textValue candidate)) s
    cases h : name == candidate
    · exact .if_false (h ▸ test) (by simpa only [propertyRule, h, Bool.false_eq_true, ↓reduceIte] using ih)
    · exact .if_true (h ▸ test) (by simpa only [propertyRule, h, ↓reduceIte] using
        (lowerProperty_evaluates rule ps value parameters text years s))

private theorem substituteText (x : String) (v : Val) (text : String) :
    substituteVal x (.immutable v) (textValue text) = textValue text :=
  substitute_streamValue x v scalar (fun _ => rfl) text.toList

private theorem substituteYears (x : String) (v : Val) :
    substituteVal x (.immutable v) (UTC.natList UTC.years) = UTC.natList UTC.years :=
  substitute_streamValue x v (fun n : Nat => num n) (fun _ => rfl) _

private theorem stringIs_substitute (v : Val) (a : Expr) (b : String) :
    subst "classifyProperty" v (stringIs a b) = stringIs (subst "classifyProperty" v a) b := by
  unfold stringIs equalNumbersCall
  simp only [subst, substitute, substituteVals, substituteExprs, substituteText]
  rfl

private theorem matchValue_substitute (v : Val) (a : Expr) (vs : List String) :
    subst "classifyProperty" v (matchValue a vs) = matchValue (subst "classifyProperty" v a) vs := by
  induction vs with
  | nil => rfl
  | cons b vs ih =>
    change Expr.ifE (subst "classifyProperty" v (stringIs a b)) (.val (flag true)) (subst "classifyProperty" v (matchValue a vs)) = _
    rw [stringIs_substitute, ih]
    rfl

private theorem lowerProperty_substitute (v : Val) (rule : PropertyRule) (ps text years : Expr) :
    subst "classifyProperty" v (lowerProperty rule ps text years) =
      lowerProperty rule (subst "classifyProperty" v ps) (subst "classifyProperty" v text) (subst "classifyProperty" v years) := by
  cases rule with
  | ignore => rfl
  | reject name =>
    change Expr.val (substituteVal "classifyProperty" (.immutable v) (calendarResult tokenValue (.error _))) = _
    simp only [calendarResult, substituteVal, substituteVals, substituteText, lowerProperty, tokenFailure]
  | component opening => cases opening <;> rfl
  | time starts => cases starts <;> rfl
  | checked upper allowed err =>
    have stable : subst "classifyProperty" v (tokenFailure err) = tokenFailure err := by
      simp only [subst, tokenFailure, substitute, calendarResult, substituteVal, substituteVals, substituteText]
    cases upper
    · change Expr.ifE (subst "classifyProperty" v (matchValue text allowed)) (tokenLiteral .metadata) (subst "classifyProperty" v (tokenFailure err)) = _
      rw [matchValue_substitute, stable]
      rfl
    · change Expr.ifE (subst "classifyProperty" v (matchValue (textCaseCall true text) allowed))
        (tokenLiteral .metadata) (subst "classifyProperty" v (tokenFailure err)) = _
      rw [matchValue_substitute, stable]
      rfl

private theorem lowerProperties_substitute (v : Val) (key ps text years : Expr)
    (table : List (String × PropertyRule)) :
    subst "classifyProperty" v (lowerProperties key ps text years table) =
      lowerProperties (subst "classifyProperty" v key) (subst "classifyProperty" v ps) (subst "classifyProperty" v text) (subst "classifyProperty" v years) table := by
  induction table with
  | nil => rfl
  | cons p rest ih =>
    obtain ⟨name,rule⟩ := p
    change Expr.ifE (subst "classifyProperty" v (stringIs key name)) (subst "classifyProperty" v (lowerProperty rule ps text years))
      (subst "classifyProperty" v (lowerProperties key ps text years rest)) = _
    rw [stringIs_substitute, lowerProperty_substitute, ih]
    rfl

def propertyClassifierFn : Val :=
  let args := Expr.var "classifyProperty"
  .recE none (some "classifyProperty")
    (lowerProperties (.structLoad args 0) (.structLoad args 1) (.structLoad args 2)
      (.val (UTC.natList UTC.years)) propertyRules)

set_option maxRecDepth 4096 in
theorem propertyClassifier_correct : ClassifiesProperty propertyClassifierFn := by
  intro name params value key parameters text s
  apply Evaluates.app (.value _ _) (.struct_cons (key.correct s) (.struct_cons (parameters.correct s)
    (.struct_cons (text.correct s) (.struct_nil _ _))))
  let data := Val.struct [textValue name,textList params,textValue value]
  let args := literal data
  let k := projectCode args 0 (v := textValue name) rfl
  let p := projectCode args 1 (v := textList params) rfl
  let v := projectCode args 2 (v := textValue value) rfl
  let years := literal (UTC.natList UTC.years)
  change Evaluates (subst "classifyProperty" data (lowerProperties
    (.structLoad (.var "classifyProperty") 0) (.structLoad (.var "classifyProperty") 1)
    (.structLoad (.var "classifyProperty") 2) (.val (UTC.natList UTC.years)) propertyRules)) s _ s
  rw [lowerProperties_substitute]
  rw [show subst "classifyProperty" data (.val (UTC.natList UTC.years)) = years.expr from
    congrArg Expr.val (substituteYears "classifyProperty" data)]
  rw [← actionResult_spec]
  exact lowerProperties_evaluates name params value propertyRules k p v years s

private def classifyDecodedFn : Val :=
  let args := Expr.var "classifyDecoded"
  let parsed := Expr.structLoad args 1
  .recE none (some "classifyDecoded")
    (.ifE (resultOk parsed) (classifyTextCall (.structLoad args 0) (.structLoad parsed 1)) parsed)

private theorem classifyDecoded_evaluates (r : Except String String)
    (input : Code (calendarResult textValue r)) (s : State) :
    Evaluates (.app (.val classifyDecodedFn) (.struct [] [.val propertyClassifierFn,input.expr])) s
      (calendarResult tokenValue (r.bind (classifyLineWith UTC.read))) s := by
  apply Evaluates.app (.value _ _) (.struct_cons (.value _ _) (.struct_cons (input.correct s) (.struct_nil _ _)))
  cases r with
  | error msg =>
    let args := literal (.struct [propertyClassifierFn, calendarResult textValue (.error msg)])
    let parsed := projectCode args 1 (v := calendarResult textValue (.error msg)) rfl
    exact .if_false (resultOk_evaluates textValue (.error msg) parsed s) (parsed.correct s)
  | ok line =>
    let args := literal (.struct [propertyClassifierFn, calendarResult textValue (.ok line)])
    let parsed := projectCode args 1 (v := calendarResult textValue (.ok line)) rfl
    let text := projectCode parsed 1 (v := textValue line) rfl
    exact .if_true (resultOk_evaluates textValue (.ok line) parsed s)
      (classifyText_evaluates propertyClassifierFn propertyClassifier_correct line
        (projectCode args 0 rfl) text s)

def calendarClassifierFn : Val :=
  -- The inner property classifier binds this name itself.
  .recE none (some "classifyProperty")
    (.app (.val classifyDecodedFn)
      (.struct [] [.val propertyClassifierFn, decodeLineCall (.var "classifyProperty")]))

set_option maxRecDepth 4096 in
theorem calendarClassifier_correct : Classifies calendarClassifierFn := by
  intro xs input s
  rw [classify_correct]
  apply Evaluates.app (.value _ _) (input.correct s)
  let data := literal (byteStream xs)
  let decoded : Code (calendarResult textValue (stringOf xs)) :=
    ⟨decodeLineCall data.expr, decodeLine_evaluates xs data⟩
  exact classifyDecoded_evaluates (stringOf xs) decoded s

end Scheduling.ICS
