import Cjr.Cangjie.ByteArtifact
import Scheduling.RuntimeFold

namespace FilterJs
open Cjr Cjr.Cangjie.ByteArtifact

/-- HTML5 parsing supplies element and attribute spans. The removal mask
covers the forbidden executable nodes and attributes in the parsed document. -/
def preserve (marked : List (Bool × UInt8)) : List UInt8 :=
  (marked.filter (!·.1)).map Prod.snd

theorem clean_document_unchanged (bytes : List UInt8) :
    preserve (bytes.map fun b => (false,b)) = bytes := by
  induction bytes with
  | nil => rfl
  | cons b bs ih => simp [preserve] at *; exact ih

theorem remove_marked_byte (b : UInt8) (rest : List (Bool × UInt8)) :
    preserve ((true,b) :: rest) = preserve rest := rfl

theorem preserve_unmarked_byte (b : UInt8) (rest : List (Bool × UInt8)) :
    preserve ((false,b) :: rest) = b :: preserve rest := rfl

def selectByte (remove : Bool) (b : Nat) :=
  if remove then (-1 : Int) else (b : Int)

theorem evaluated_byte_decision (remove : Bool) (b : Nat) (s : State) :
    Evaluates (.ifE (.val (.lit (.bool remove))) (int (-1)) (int b)) s
      (.lit (.int (selectByte remove b))) s := by
  cases remove
  · exact .if_false (.value _ _) (.value _ _)
  · exact .if_true (.value _ _) (.value _ _)

section RuntimeDeletion
open Scheduling

private def byteValue (n : UInt8) : Val := num n.toNat
private def markedValue (item : Bool × UInt8) : Val := .struct [flag item.1, byteValue item.2]

private def keepByte (reversed : List UInt8) (item : Bool × UInt8) : List UInt8 :=
  if item.1 then reversed else item.2 :: reversed

private def keepByteFn : Val :=
  let args := Expr.var "keepByteArgs"
  let acc := Expr.structLoad args 0
  let item := Expr.structLoad args 1
  .recE none (some "keepByteArgs")
    (.ifE (.structLoad item 0) acc (streamCons (.structLoad item 1) acc))

private theorem keepByte_evaluates (reversed : List UInt8) (item : Bool × UInt8)
    (acc : Code (streamValue byteValue reversed)) (marked : Code (markedValue item)) (s : State) :
    Evaluates (.app (.val keepByteFn) (.struct [] [acc.expr, marked.expr])) s
      (streamValue byteValue (keepByte reversed item)) s := by
  apply Evaluates.app (.value _ _)
    (.struct_cons (acc.correct s) (.struct_cons (marked.correct s) (.struct_nil _ _)))
  let args := literal (.struct [streamValue byteValue reversed, markedValue item])
  let previous := projectCode args 0 (v := streamValue byteValue reversed) rfl
  let record := projectCode args 1 (v := markedValue item) rfl
  let dropByte := projectCode record 0 (v := flag item.1) rfl
  let byte := projectCode record 1 (v := byteValue item.2) rfl
  cases h : item.1 with
  | false =>
    rw [show keepByte reversed item = item.2 :: reversed by simp [keepByte, h]]
    exact .if_false (h ▸ dropByte.correct s) (streamCons_evaluates byteValue byte previous s)
  | true =>
    rw [show keepByte reversed item = reversed by simp [keepByte, h]]
    exact .if_true (h ▸ dropByte.correct s) (previous.correct s)

private theorem keepByte_fold (marked : List (Bool × UInt8)) (reversed : List UInt8) :
    marked.foldl keepByte reversed = (preserve marked).reverse ++ reversed := by
  induction marked generalizing reversed with
  | nil => rfl
  | cons x xs ih =>
    obtain ⟨dropByte, byte⟩ := x
    rw [List.foldl_cons, ih]
    cases dropByte
    · rw [preserve_unmarked_byte]
      simp [keepByte, List.reverse_cons, List.append_assoc]
    · rw [remove_marked_byte]
      simp [keepByte]

/-- Execute the deletion of a runtime mask in CJR. The parser supplies the
marks and the program preserves the order and value of every unmarked byte. -/
def deleteMarked (input : Expr) : Expr :=
  reverseStreamCall (foldStreamCall (.val keepByteFn) (.val emptyStream) input)

theorem deleteMarked_evaluates (marked : List (Bool × UInt8))
    (input : Code (streamValue markedValue marked)) (s : State) :
    Evaluates (deleteMarked input.expr) s (streamValue byteValue (preserve marked)) s := by
  let reversed : Code (streamValue byteValue (marked.foldl keepByte [])) :=
    ⟨foldStreamCall (.val keepByteFn) (.val emptyStream) input.expr,
      foldStream_evaluates (streamValue byteValue) markedValue keepByte keepByteFn keepByte_evaluates
        [] marked (literal keepByteFn) (literal emptyStream) input⟩
  simpa only [keepByte_fold, List.append_nil, List.reverse_reverse] using
    reverseStream_evaluates byteValue (marked.foldl keepByte []) reversed s

theorem deleteMarked_clean_evaluates (bytes : List UInt8)
    (input : Code (streamValue markedValue (bytes.map fun byte => (false, byte)))) (s : State) :
    Evaluates (deleteMarked input.expr) s (streamValue byteValue bytes) s := by
  simpa only [clean_document_unchanged] using deleteMarked_evaluates _ input s

end RuntimeDeletion

/-- The original verifier's eleventh fixture, taken from its Python source. -/
def emptyElementsFixture : String :=
  let verifier := include_str "upstream/tests/test_outputs.py"
  let excerpt := ((verifier.splitOn "# 11. Empty elements and self-closing tags")[1]?).getD ""
  ((excerpt.splitOn "\"\"\"")[1]?).getD ""

/-- Observed serialization for the fixture under the verifier's pinned
BeautifulSoup parser. Only the filesystem and parser observation are external. -/
def emptyElementsExpected : String :=
  "<!DOCTYPE html>\n\n<html>\n<head><title>Empty Elements</title></head>\n<body>\n" ++
  "<h1>Page with breaks</h1>\n<p>First paragraph<br/>with a line break.</p>\n" ++
  "<hr/>\n<p>Second paragraph after horizontal rule.</p>\n<img alt=\"Logo\" src=\"logo.png\"/>\n" ++
  "<p>Text after image.</p>\n</body>\n</html>"

def comparedCharacters (text : String) : List Char :=
  text.toList.filter (fun c => c != ' ' && c != '\n')

def acceptsPreservation (expected output : String) : Prop :=
  comparedCharacters expected = comparedCharacters output

set_option maxRecDepth 8192 in
set_option maxHeartbeats 2000000 in
theorem clean_fixture_conflict : ¬ acceptsPreservation emptyElementsExpected emptyElementsFixture := by
  unfold acceptsPreservation
  native_decide

/-- The only assumption about the external parser is its observed result on
this one clean fixture. The contradiction holds for any CJR program and
decoding of its result. -/
theorem cannot_preserve_and_pass (program : Expr) (initial : State)
    (decode : Val → Option String) (normalize : String → String)
    (observed : normalize emptyElementsFixture = emptyElementsExpected) :
    ¬ ∃ output final text, Evaluates program initial output final ∧
      decode output = some text ∧ text = emptyElementsFixture ∧
      acceptsPreservation (normalize emptyElementsFixture) text := by
  rintro ⟨_, _, text, _, _, rfl, accepted⟩
  rw [observed] at accepted
  exact clean_fixture_conflict accepted

def script := "#!/bin/sh\nset -eu\ncd /app\n" ++
  "python -m pip install --no-cache-dir --target /app/filter_vendor html5lib==1.1\n" ++
  "cat > /app/filter.py <<'CJR_FILTER'\n" ++ (include_str "filter.py.inc") ++ "CJR_FILTER\n"

def bytes := script.toUTF8.data.toList
theorem emitted_filter (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end FilterJs
