import Cjr.Cangjie.ByteArtifact

namespace BuildPmars
open Cjr Cjr.Cangjie.ByteArtifact

def source := "pmars=0.9.4-1"
def target := "/usr/local/bin/pmars"
def macros := ["EXT94", "PERMUTATE", "RWLIMIT"]
def flags := "-O2 -fcommon " ++ String.intercalate " " (macros.map ("-D" ++ ·))

theorem source_and_destination :
    source = "pmars=0.9.4-1" ∧ target = "/usr/local/bin/pmars" := by decide

theorem headless_debugger :
    "SERVER" ∉ macros ∧ "GRAPHX" ∉ macros ∧ "XWINGRAPHX" ∉ macros ∧
    "DOSGRAPHX" ∉ macros ∧ "NOCDB" ∉ macros := by decide

/-- Debian APT supplies the authenticated source package. The pMARS
makefile uses CFLAGS and LIB to select compilation and linking features. -/
def script : String := "#!/bin/sh\nset -eu\n" ++
  "export DEBIAN_FRONTEND=noninteractive\n" ++
  "sed -i 's/^Types: deb$/Types: deb deb-src/' /etc/apt/sources.list.d/debian.sources\n" ++
  "apt-get update\napt-get install -y --no-install-recommends build-essential dpkg-dev\ncd /app\n" ++
  s!"apt-get source '{source}'\ncd pmars-0.9.4/src\n" ++
  s!"make -f Makefile CFLAGS='{flags}' LIB=''\ninstall -m755 pmars '{target}'\n"

def bytes := script.toUTF8.data.toList

theorem emitted_build (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end BuildPmars
