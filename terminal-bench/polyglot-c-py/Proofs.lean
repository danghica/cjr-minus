import Cjr.Benchmarks.Fibonacci
import Cjr.Cangjie.ByteArtifact

namespace PolyglotCPy
open Cjr Cjr.Benchmarks.Fibonacci Cjr.Cangjie.ByteArtifact

def pythonSource := "import sys\n\nsys.set_int_max_str_digits(0)\nn = int(sys.argv[1])\nif n < 0:\n    raise SystemExit(1)\na, b = 0, 1\nfor _ in range(n):\n    a, b = b, a + b\nprint(a)\n"
def programSource := "#if 0\n\"\"\"\n#endif\n#define FIRST_FIB 0\n" ++
  (include_str "../polyglot_fib_c.inc") ++ "\n#if 0\n\"\"\"\n" ++ pythonSource ++ "#endif\n"
def sourceBytes := programSource.toUTF8.data.toList

theorem recurrence_returns_fib (n : Nat) (s : State) :
    Evaluates (repeatNext 0 1 n) s (value (fib n, fib (n + 1))) s := by
  have h : pair 0 1 n = (fib n, fib (n+1)) := by
    simpa only [Nat.zero_add] using pair_at 0 n
  rw [← h]
  exact repeat_correct 0 1 n s

theorem emitted_source (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction sourceBytes).body)) (int pos)) s
      (.lit (.int ((sourceBytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct sourceBytes pos s

end PolyglotCPy
