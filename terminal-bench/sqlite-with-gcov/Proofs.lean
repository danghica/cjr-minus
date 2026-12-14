import Cjr.Cangjie.ByteArtifact

namespace SQLiteGCov
open Cjr Cjr.Cangjie.ByteArtifact

def source := "vendor/sqlite-fossil-release.tar.gz"
def directory := "/app/sqlite"
def binary := "/usr/local/bin/sqlite3"
def cflags := ["-O0", "--coverage", "-fprofile-abs-path"]
def ldflags := ["--coverage"]

/-- GCC inserts coverage counters and emits compile-time notes. Absolute
profile paths keep the data next to the build when run from another directory. -/
theorem coverage_switches : "--coverage" ∈ cflags ∧ "--coverage" ∈ ldflags ∧
    "-fprofile-abs-path" ∈ cflags := by decide

theorem paths : source = "vendor/sqlite-fossil-release.tar.gz" ∧ directory = "/app/sqlite" ∧
    binary = "/usr/local/bin/sqlite3" := by decide

def script := "#!/bin/bash\nset -euo pipefail\ncd /app\n" ++
  "sha256sum -c vendor/sqlite-fossil-release.tar.gz.sha256\n" ++
  "apt-get update\nDEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends build-essential tcl-dev\n" ++
  s!"tar -xzf {source} -C /app\ncd {directory}\n" ++
  s!"CFLAGS='{String.intercalate " " cflags}' LDFLAGS='{String.intercalate " " ldflags}' ./configure --disable-readline\n" ++
  s!"make -j2 sqlite3\nln -sfn {directory}/sqlite3 {binary}\n"

def bytes := script.toUTF8.data.toList
theorem emitted_build (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end SQLiteGCov
