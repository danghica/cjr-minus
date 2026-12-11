import Cjr.Cangjie.ByteArtifact

namespace LargeText
open Cjr
open Cjr.Cangjie.ByteArtifact

inductive Macro where
  | removeSpaces | reverseAndUppercase | appendStatus
  deriving DecidableEq

def Macro.register : Macro → Char
  | .removeSpaces => 'a'
  | .reverseAndUppercase => 'b'
  | .appendStatus => 'c'

/-- Each string is the literal argument passed to Vim's setreg.
Escaped key names become a single keystroke in the loaded register. -/
def Macro.keystrokes : Macro → String
  | .removeSpaces => ":s/ //g\\<CR>"
  | .reverseAndUppercase => ":s/\\\\v^([^,]+),([^,]+),([^,]+)$/\\\\U\\\\3;\\\\2;\\\\1/\\<CR>"
  | .appendStatus => "A;OK\\<Esc>"

def macros : List Macro := [.removeSpaces, .reverseAndUppercase, .appendStatus]

def definition (m : Macro) : String := s!"call setreg('{m.register}', \"{m.keystrokes}\")\n"
def execution (m : Macro) : String := s!":%normal! @{m.register}\n"
def script := String.join (macros.map definition ++ macros.map execution ++ [":wq\n"])
def scriptBytes := script.toUTF8.data.toList

theorem all_registers_used : macros.map Macro.register = ['a','b','c'] := rfl

theorem macros_distinct_and_nonempty :
    (macros.map Macro.keystrokes).Nodup ∧ ∀ m ∈ macros, m.keystrokes ≠ "" := by
  constructor
  · decide
  · intro m _
    cases m <;> decide

/-- The escaped source spelling is an upper bound for the loaded macro length. -/
theorem keystroke_budget : (macros.map (·.keystrokes.length)).sum < 200 := by decide

abbrev Field := List Char

def padded (field : Field) (left right : Nat) : Field :=
  List.replicate left ' ' ++ field ++ List.replicate right ' '

def removeSpaces (field : Field) := field.filter (· != ' ')

theorem remove_padding (field : Field) (left right : Nat) (h : ' ' ∉ field) :
    removeSpaces (padded field left right) = field := by
  have clean : field.filter (· != ' ') = field := by
    apply List.filter_eq_self.mpr
    intro c hc
    have ne : c ≠ ' ' := fun e => h (e ▸ hc)
    simp [ne]
  simp [removeSpaces, padded, List.filter_append, clean]

/-- The Vim boundary interprets the anchored pattern over three nonempty,
comma-free fields. The substitutions uppercase the captures, print in reverse
order with semicolons, and append the fixed status field. -/
def transformed (a b c : Field) : Field :=
  c.map Char.toUpper ++ [';'] ++ b.map Char.toUpper ++ [';'] ++ a.map Char.toUpper ++ [';', 'O', 'K']

theorem padded_row_matches (a b c : Field) (leftA rightA leftB rightB leftC rightC : Nat)
    (ha : ' ' ∉ a) (hb : ' ' ∉ b) (hc : ' ' ∉ c) :
    transformed (removeSpaces (padded a leftA rightA)) (removeSpaces (padded b leftB rightB))
      (removeSpaces (padded c leftC rightC)) = transformed a b c := by
  rw [remove_padding _ _ _ ha, remove_padding _ _ _ hb, remove_padding _ _ _ hc]

theorem emitted_macro_script (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction scriptBytes).body)) (int pos)) s
      (.lit (.int ((scriptBytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct scriptBytes pos s

end LargeText
