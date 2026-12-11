import Cjr.Benchmarks.Fibonacci
import Cjr.Cangjie.ByteArtifact

namespace PolyglotRustC
open Cjr Cjr.Benchmarks.Fibonacci Cjr.Cangjie.ByteArtifact

def programSource := "/*/*/\n#define FIRST_FIB 1\n" ++ (include_str "../polyglot_fib_c.inc") ++
  "\n#if 0\n// */ */\n" ++ (include_str "fib-rust.inc") ++ "\nconst _: &str = r#\"\n#endif\n//\"#;\n"
def sourceBytes := programSource.toUTF8.data.toList

theorem recurrence_returns_shifted_fib (n : Nat) (s : State) :
    Evaluates (repeatNext 1 1 n) s (value (fib (n+1), fib (n+2))) s := by
  have h := pair_at 1 n
  have hn : 1 + n = n + 1 := by omega
  rw [hn] at h
  change pair 1 1 n = (fib (n+1), fib (n+2)) at h
  rw [← h]
  exact repeat_correct 1 1 n s

theorem emitted_source (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction sourceBytes).body)) (int pos)) s
      (.lit (.int ((sourceBytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct sourceBytes pos s

end PolyglotRustC
