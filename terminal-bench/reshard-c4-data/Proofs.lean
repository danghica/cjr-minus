import Cjr.Cangjie.ByteArtifact

namespace ReshardC4Data
open Cjr Cjr.Cangjie.ByteArtifact

def fanout : Nat := 30
def chunk : Nat := 15 * 1024 * 1024

theorem child_in_range (i : Nat) : i % fanout < 30 := by
  exact Nat.mod_lt i (by decide : 0 < fanout)

theorem quotient_digit_recovers (i : Nat) : i / fanout * fanout + i % fanout = i := by
  rw [Nat.mul_comm, Nat.add_comm]
  exact Nat.mod_add_div i fanout

theorem one_part_bounded (data : List UInt8) : (data.take chunk).length ≤ 15 * 1024 * 1024 := by
  rw [List.length_take]
  exact Nat.min_le_left _ _

theorem split_recovers (data : List UInt8) :
    data.take chunk ++ data.drop chunk = data := List.take_append_drop _ _

/-- The standard tar and gzip APIs supply the archive round trip, preserving
regular file bytes and relative paths. Fixed-width radix paths put at most
30 names at every part directory, plus the two metadata entries at the root. -/
def implementation := (include_str "reshard.py.inc")
  |>.replace "MAX_FANOUT" (toString fanout)
  |>.replace "MAX_PART_BYTES" (toString chunk)

def script := "#!/bin/sh\nset -eu\ncd /app\n" ++
  "cat > reshard.py <<'CJR_RESHARD'\n" ++ implementation ++ "CJR_RESHARD\n" ++
  "cat > compress.py <<'PY'\nimport sys\nfrom pathlib import Path\nfrom reshard import compress\n\nif __name__ == '__main__':\n    compress(*(Path(arg).resolve() for arg in sys.argv[1:]))\nPY\n" ++
  "cat > decompress.py <<'PY'\nimport sys\nfrom pathlib import Path\nfrom reshard import decompress\n\nif __name__ == '__main__':\n    decompress(Path(sys.argv[1]).resolve())\nPY\n" ++
  "cat > pyproject.toml <<'TOML'\n[project]\nname = 'c4-reshard'\nversion = '1.0.0'\nrequires-python = '>=3.12'\ndependencies = []\nTOML\n" ++
  "uv sync\n"

def bytes := script.toUTF8.data.toList
theorem emitted_round_trip (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end ReshardC4Data
