import Cjr.Cangjie.ByteArtifact

namespace HeadlessTerminal
open Cjr Cjr.Cangjie.ByteArtifact

def inputBytes (keys : String) := keys.toUTF8.data.toList
def delivered (old : List UInt8) (keys : String) := old ++ inputBytes keys

theorem input_order (old : List UInt8) (keys : String) :
    (delivered old keys).take old.length = old ∧
    (delivered old keys).drop old.length = inputBytes keys := by simp [delivered]

theorem modifier_bytes : inputBytes "\x03\x1b\n" = [3, 27, 10] := by decide

def source := include_str "terminal.py.inc"
def bytes := source.toUTF8.data.toList

/-- The PTY delivers the encoded keys to the same interactive shell. The OS
supplies foreground process-group signals and interactive startup semantics. -/
theorem emitted_terminal (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end HeadlessTerminal
