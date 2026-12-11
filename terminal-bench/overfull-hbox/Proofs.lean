import Cjr.Cangjie.ByteArtifact

namespace OverfullHbox
open Cjr Cjr.Cangjie.ByteArtifact

inductive Atom where
  | delimiter (text : String)
  | token (text : String)
  deriving Repr

def finish (rev : List Char) : List Atom :=
  if rev.isEmpty then [] else [.token (String.mk rev.reverse)]

def tokenize (rev : List Char) : List Char → List Atom
  | [] => finish rev
  | '-' :: '-' :: '-' :: tail => finish rev ++ .delimiter "---" :: tokenize [] tail
  | c :: tail =>
    if c.isWhitespace then finish rev ++ .delimiter (String.singleton c) :: tokenize [] tail
    else tokenize (c :: rev) tail

def wordChar (c : Char) := c.isAlphanum || c == '_'

def parts (s : String) : String × String × String :=
  let a := s.toList.takeWhile (!wordChar ·)
  let rem := s.toList.drop a.length
  let z := rem.reverse.takeWhile (!wordChar ·)
  (String.mk a, String.mk (rem.take (rem.length - z.length)), String.mk z.reverse)

def synonyms := (include_str "upstream/environment/tests/synonyms.txt").splitOn "\n" |>.map (fun line => line.trim.splitOn ", ")

def allowed (a b : Atom) : Bool :=
  match a,b with
  | .delimiter x, .delimiter y => x == y
  | .token x, .token y =>
    let (px, wx, sx) := parts x
    let (py, wy, sy) := parts y
    (x == y) || (px == py && sx == sy && synonyms.any (fun family =>
      family.contains wx && family.contains wy))
  | _, _ => false

def original := include_str "upstream/environment/tests/input.tex"
def edited := include_str "input.tex.inc"

theorem replacements_authorized :
    let initial := tokenize [] original.toList
    let output := tokenize [] edited.toList
    initial.length = output.length ∧ (initial.zip output).all (fun (a,b) => allowed a b) = true := by
  native_decide

/-- The TeX compiler supplies line breaking and writes the PDF and log.
The script accepts compilation only if the log reports no overfull hbox. -/
def script :=
  "#!/bin/sh\nset -eu\ncd /app\ncat > input.tex <<'CJR_TEX'\n" ++ edited ++
  "CJR_TEX\npdflatex -interaction=nonstopmode -halt-on-error main.tex\n" ++
  "! grep -F 'Overfull \\hbox' main.log\n"

def bytes := script.toUTF8.data.toList
theorem emitted_document (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end OverfullHbox
