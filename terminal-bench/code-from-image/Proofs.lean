import Cjr.Cangjie.ByteArtifact

namespace CodeFromImage
open Cjr Cjr.Cangjie.ByteArtifact

def salt := "0000TBENCH-SALT"
def indices := List.range 32 ++ List.range 10

/-- SHA-256 supplies 32 bytes at the boundary. These are the exact second-pass
bytes, with the ten-byte prefix repeated before the salt. -/
def secondInput (digest : List UInt8) := indices.filterMap (digest[·]?) ++ salt.toUTF8.data.toList

theorem range_read (xs : List UInt8) (k : Nat) :
    (List.range k).filterMap (xs[·]?) = xs.take k := by
  induction k with
  | zero => rfl
  | succ k ih =>
    rw [List.range_succ, List.filterMap_append, ih]
    cases h : xs[k]? with
    | none =>
      have hn : xs.length ≤ k := List.getElem?_eq_none_iff.mp h
      simp [List.take_of_length_le, hn, Nat.le_succ_of_le hn]
    | some x =>
      have hk := List.getElem?_eq_some_iff.mp h
      obtain ⟨hk, rfl⟩ := hk
      rw [List.take_succ_eq_append_getElem hk]
      simp only [List.filterMap_cons, h, List.filterMap_nil]

theorem image_message (digest : List UInt8) (h : digest.length = 32) :
    secondInput digest = digest ++ digest.take 10 ++ salt.toUTF8.data.toList := by
  unfold secondInput indices
  rw [List.filterMap_append, range_read, range_read, List.take_of_length_le (Nat.le_of_eq h)]

def script := "#!/bin/sh\nset -eu\npython3 - <<'PY'\nfrom hashlib import sha256\nfrom pathlib import Path\n" ++
  "digest = sha256(Path('/app/code.png').read_bytes()).digest()\n" ++
  s!"indices = [{String.intercalate ", " (indices.map toString)}]\n" ++
  s!"message = bytes(digest[i] for i in indices) + b'{salt}'\n" ++
  "Path('/app/output.txt').write_text(sha256(message).hexdigest() + '\\n', encoding='ascii')\nPY\n"

def bytes := script.toUTF8.data.toList
theorem emitted_algorithm (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end CodeFromImage
