import Cjr.Cangjie.ByteArtifact

namespace BuildPovRay
open Cjr Cjr.Cangjie.ByteArtifact

def sourceDir := "/app/povray-2.2"
def installPath := "/usr/local/bin/povray"
def origin := "https://www.povray.org/ftp/pub/povray/Old-Versions/Official-2.2/"
def archives := ["POVSRC.TAR.Z", "POVDOC.TAR.Z", "POVSCN.TAR.Z"]
def includeDir := sourceDir ++ "/povdoc/include"
def scene := "/app/deps/illum1.pov"

theorem archive_release :
    origin = "https://www.povray.org/ftp/pub/povray/Old-Versions/Official-2.2/" ∧ archives.head? = some "POVSRC.TAR.Z" := by decide

theorem requested_paths :
    sourceDir = "/app/povray-2.2" ∧ installPath = "/usr/local/bin/povray" ∧
    includeDir = "/app/povray-2.2/povdoc/include" ∧ scene = "/app/deps/illum1.pov" := by decide

/-- Tar supplies the upstream files, GCC the native binary, and the runtime
renders the scene. The commands only write under sourceDir and installPath. -/
def script : String := "#!/bin/sh\nset -eu\n" ++
  "export DEBIAN_FRONTEND=noninteractive\n" ++
  "apt-get update\napt-get install -y --no-install-recommends gcc libc6-dev make ncompress\n" ++
  s!"mkdir -p '{sourceDir}'\ncd '{sourceDir}'\n" ++
  String.join (archives.map fun archive =>
    s!"curl --fail --location --retry 3 --output '{archive}' '{origin}{archive}'\ntar -xZf '{archive}'\n") ++
  "cp machine/unix/* source/\ncd source\ncp unixconf.h config.h\n" ++
  "make -f unix.mak CFLAGS='-c -O2 -std=gnu89 -fcommon -Wno-implicit-int -Wno-implicit-function-declaration'\n" ++
  s!"install -m755 povray '{installPath}'\n"

def bytes := script.toUTF8.data.toList
theorem emitted_build (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end BuildPovRay
