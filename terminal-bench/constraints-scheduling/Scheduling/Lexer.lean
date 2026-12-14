import Scheduling.Reader

namespace Scheduling.ICS
open Cjr

private abbrev Rows := Bytes × List Bytes
private def rowsVal (r : Rows) := Val.struct [byteCells r.1, cells byteCells r.2]
def pushByte (b : Nat) (r : Bytes × List Bytes) : Bytes × List Bytes :=
  if b = 10 then ([],r.1 :: r.2) else (b :: r.1,r.2)

private def pushCode (b : Nat) (r : Rows) (c : Code (rowsVal r)) : Code (rowsVal (pushByte b r)) := by
  let col : Code (byteCells r.1) := ⟨.structLoad c.expr 0, fun s =>
    steps_trans (steps_under (.structLoadCtx 0) (c.correct s))
      (Evaluates.struct_field [byteCells r.1,cells byteCells r.2] (i := 0) (by rfl) s)⟩
  let rest : Code (cells byteCells r.2) := ⟨.structLoad c.expr 1, fun s =>
    steps_trans (steps_under (.structLoadCtx 1) (c.correct s))
      (Evaluates.struct_field [byteCells r.1,cells byteCells r.2] (i := 1) (by rfl) s)⟩
  let yes := consCode (literal (byteCells [])) (consCode col rest)
  let no := consCode (consCode (literal (num b)) col) rest
  let cond : Code (flag (decide (b = 10))) := op .eq (literal (num b)) (literal (num 10))
    (by by_cases h : b = 10
        · subst b; rfl
        · have hi : (b : Int) ≠ 10 := by omega
          simp [binOpEval,flag,h,hi])
  have out := branch cond yes no
  have eqn : (if decide (b = 10) then rowsVal ([],r.1 :: r.2) else rowsVal (b :: r.1,r.2)) =
      rowsVal (pushByte b r) := by by_cases b = 10 <;> simp [pushByte, *]
  exact eqn ▸ out

private def scanReverse (r : Rows) (c : Code (rowsVal r)) :
    (xs : Bytes) → Code (rowsVal (xs.foldl (fun a b => pushByte b a) r))
  | [] => c
  | x :: xs => scanReverse (pushByte x r) (evaluated (pushCode x r c)) xs

private def scanRows (bs : Bytes) : Code (rowsVal (bs.foldr pushByte ([],[]))) := by
  simpa using scanReverse ([],[]) (literal (rowsVal ([],[]))) bs.reverse

def physical (bs : Bytes) : List Bytes :=
  match interpret (scanRows bs) with
  | .struct [h,ts] => (decodeCells readNum h).getD [] ::
      (decodeCells (decodeCells readNum) ts).getD []
  | _ => []

theorem physical_correct (bs : Bytes) :
    physical bs = let r := bs.foldr pushByte ([],[]); r.1 :: r.2 := by
  simp [physical,interpret_correct,rowsVal,decode_cells (enc := fun n : Nat => num n)
    (dec := readNum) (fun _ => rfl),decode_cells (enc := byteCells) (dec := decodeCells readNum)
      (fun xs => decode_cells (enc := fun n : Nat => num n) (dec := readNum) (fun _ => rfl) xs)]

/-- The lexical grammar permits LF or CRLF and empty separator lines. Folding
removes one leading space or tab before UTF-8 decoding. A separator cannot
start a folded content line. -/
def unfoldStep (lines : List Bytes) (line : Bytes) : Except String (List Bytes) :=
  if line.contains 13 || line.contains 0 then .error "invalid control byte in calendar"
  else if line.head? == some 32 || line.head? == some 9 then
    match lines with
    | previous :: rest =>
      if previous.isEmpty then .error "orphan folded line"
      else .ok ((previous ++ line.drop 1) :: rest)
    | [] => .error "orphan folded line"
  else .ok (line :: lines)

def stripCR (raw : Bytes) : Bytes := if raw.getLast? == some 13 then raw.dropLast else raw

def unfoldLines (rows : List Bytes) (terminated : Bool) : Except String (List Bytes) :=
  if !terminated && (rows.getLast?.bind List.getLast?) == some 13 then .error "bare CR at end of calendar"
  else (forIn rows [] fun raw lines => ForInStep.yield <$> unfoldStep lines (stripCR raw)).map
    (fun lines => lines.reverse.filter (!·.isEmpty))

def logicalLines (bs : Bytes) := unfoldLines (physical bs) (bs.getLast? == some 10)

def specifiedLines (bs : Bytes) :=
  let r := bs.foldr pushByte ([],[])
  unfoldLines (r.1 :: r.2) (bs.getLast? == some 10)

theorem logicalLines_correct (bs : Bytes) : logicalLines bs = specifiedLines bs := by
  simp [logicalLines,physical_correct,specifiedLines]

/-- Lexing preserves every source byte, including empty lines and the final LF. -/
theorem physical_lossless (bs : Bytes) : List.intercalate [10] (physical bs) = bs := by
  rw [physical_correct]
  induction bs with
  | nil => rfl
  | cons b bs ih =>
    simp only [List.foldr_cons]
    cases he : bs.foldr pushByte ([],[]) with
    | mk line rest =>
      simp only [he] at ih
      by_cases hb : b = 10
      · subst b
        simpa [pushByte,List.intercalate] using congrArg (10 :: ·) ih
      · cases rest <;> simpa [pushByte,hb,List.intercalate] using congrArg (b :: ·) ih

def stringOf (xs : Bytes) : Except String String :=
  match String.fromUTF8? ⟨(xs.map UInt8.ofNat).toArray⟩ with
  | some s => .ok s
  | none => .error "invalid UTF-8 on an unfolded calendar line"

/-- UTC decimal fields are evaluated in CJR from their ASCII digits. -/
private def decimalCode (xs : Bytes) : (acc : Nat) → Code (num acc) →
    Code (num (xs.foldl (fun (a b : Nat) => a*10+(b-48)) acc : Nat)) :=
  match xs with
  | [] => fun _ c => c
  | x :: xs => fun acc c => by
    let d : Code (num (x-48 : Nat)) := if h : x ≥ 48 then
      op .minus (literal (num x)) (literal (num 48)) (by simp [num,binOpEval,Int.ofNat_sub h])
      else by rw [Nat.sub_eq_zero_of_le (by omega : x ≤ 48)]; exact literal _
    exact decimalCode xs (acc*10+(x-48)) (plus (times c (literal (num 10))) d)

def decimalVM (xs : Bytes) := (readNum (interpret (decimalCode xs 0 (literal (num 0))))).getD 0

@[simp] theorem decimalVM_correct (xs : Bytes) : decimalVM xs = UTC.decimal xs := by
  simp [decimalVM,interpret_correct,readNum,UTC.decimal]

def timestamp (xs : Bytes) : Option Nat := do
  let [a,b,c,d,e,f,g,h,84,i,j,k,l,m,n,90] := xs | none
  let parts := [[a,b,c,d],[e,f],[g,h],[i,j],[k,l],[m,n]]
  guard (parts.all fun part => part.all fun x => 48 ≤ x && x ≤ 57)
  let date : UTC.Fields := ⟨decimalVM [a,b,c,d],decimalVM [e,f],decimalVM [g,h],
    decimalVM [i,j],decimalVM [k,l],decimalVM [m,n]⟩
  date.seconds

theorem timestamp_correct (xs : Bytes) : timestamp xs = UTC.read xs := by
  unfold timestamp UTC.read UTC.readFields
  split <;> simp [decimalVM_correct,guard] <;> split <;> rfl

def component (opening : Bool) (value : String) : Except String Token :=
  match value.toUpper with
  | "VCALENDAR" => return if opening then .beginCalendar else .endCalendar
  | "VEVENT" => return if opening then .beginEvent else .endEvent
  | _ => throw s!"unsupported component {value}"

def classifyProperty (parseTime : Bytes → Option Nat) (name : String) (params : List String)
    (value : String) : Except String Token := do
  match name with
  | "BEGIN" | "END" =>
    unless params.isEmpty do throw "unexpected component parameter"
    component (name == "BEGIN") value
  | "DTSTART" | "DTEND" =>
    unless params.isEmpty || params == ["VALUE=DATE-TIME"] do throw s!"unsupported {name} parameters"
    let some t := parseTime (utf8 value) | throw s!"expected a valid UTC timestamp for {name}"
    return if name == "DTSTART" then .start t else .stop t
  | "VERSION" => if value == "2.0" then return .metadata else throw "unsupported calendar version"
  | "METHOD" => if ["PUBLISH","REQUEST"].contains value.toUpper then return .metadata else throw "unsupported calendar method"
  | "CALSCALE" => if value.toUpper == "GREGORIAN" then return .metadata else throw "unsupported calendar scale"
  | "RRULE" | "RDATE" | "EXDATE" | "EXRULE" | "RECURRENCE-ID" | "DURATION" | "TZID" | "FREEBUSY" =>
    throw s!"unsupported scheduling property {name}"
  | "TRANSP" => if value.toUpper == "OPAQUE" then return .metadata else throw "unsupported transparency"
  | "STATUS" => if value.toUpper == "CONFIRMED" then return .metadata else throw "unsupported event status"
  | _ => return .metadata

def classifyLineWith (parseTime : Bytes → Option Nat) (line : String) : Except String Token :=
  match line.splitOn ":" with
  | [] => .error "empty content line"
  | head :: parts =>
    if parts.isEmpty then .error "missing colon on content line"
    else
      let value := String.intercalate ":" parts
      match head.toUpper.splitOn ";" with
      | [] => .error "missing property name"
      | name :: params =>
        if !name.isEmpty && name.toList.all (fun c => c.isAlphanum || c == '-') then
          classifyProperty parseTime name params value
        else .error "invalid property name"

def classifyWith (parseTime : Bytes → Option Nat) (xs : Bytes) : Except String Token :=
  (stringOf xs).bind (classifyLineWith parseTime)

def classify := classifyWith timestamp

theorem classify_correct : classify = classifyWith UTC.read := by
  rw [classify, funext timestamp_correct]

def calendar (bs : Bytes) : Except String (List Busy) := do
  let lines ← logicalLines bs
  let tokens ← lines.mapM classify
  let some events := readTokens tokens | throw "invalid VCALENDAR/VEVENT structure or interval"
  return events

end Scheduling.ICS
