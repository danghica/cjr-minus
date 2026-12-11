import Cjr.Cangjie.ByteArtifact

namespace VectorOps
open Cjr Cjr.Cangjie.ByteArtifact

def package := "vectorops"
def version := "0.1.0"
def port := 8080
def index := "/app/vector-index/simple"

def metadata := s!"from setuptools import setup\nsetup(name='{package}', version='{version}', packages=['{package}'])\n"

theorem requested_package : package = "vectorops" ∧ version = "0.1.0" ∧ port = 8080 := by decide

/-- Integer numerators after each input vector is expressed over a common
denominator. Python's Fraction and float conversion are external arithmetic
operations. The dot product uses exact intermediate products and sums. -/
def dot (xs : List (Int × Int)) : Int := (xs.map (fun (a,b) => a*b)).sum

def dotExpression : List (Int × Int) → Expr
  | [] => int 0
  | (a,b) :: rest => .binOp .plus (.binOp .mul (int a) (int b)) (dotExpression rest)

theorem numerator_dot (pairs : List (Int × Int)) (s : State) :
    Evaluates (dotExpression pairs) s (.lit (.int (dot pairs))) s := by
  induction pairs with
  | nil => exact .value _ _
  | cons p ps ih =>
    rcases p with ⟨a,b⟩
    exact .binop (.binop (.value _ _) (.value _ _) rfl) ih rfl

def api := include_str "vectorops.py.inc"
def shellWrite (path text : String) := s!"cat > {path} <<'BENCHMARK_FILE'\n{text}\nBENCHMARK_FILE\n"

def script := "#!/bin/sh\nset -eu\n" ++ s!"mkdir -p /app/source/{package} {index}/{package}\n" ++
  shellWrite "/app/source/setup.py" metadata ++ shellWrite s!"/app/source/{package}/__init__.py" api ++
  s!"python -m pip wheel --no-deps --no-build-isolation --wheel-dir {index}/{package} /app/source\n" ++
  s!"python -m http.server {port} --bind 127.0.0.1 --directory /app/vector-index >/tmp/vectorops-http.log 2>&1 &\n" ++
  s!"curl --retry 5 --retry-connrefused --fail --silent --show-error http://127.0.0.1:{port}/simple/{package}/ >/dev/null\n"

def bytes := script.toUTF8.data.toList

theorem emitted_package_setup (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end VectorOps
