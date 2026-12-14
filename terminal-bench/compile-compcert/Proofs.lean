import Cjr.Cangjie.ByteArtifact

namespace CompileCompcert
open Cjr Cjr.Cangjie.ByteArtifact

def release := "3.13.1"
def releaseURL := "https://codeload.github.com/AbsInt/CompCert/tar.gz/refs/tags/v" ++ release
def source := "/tmp/CompCert"
def target (machine : String) : Option String :=
  if machine == "x86_64" then some "x86_64-linux"
  else if machine == "aarch64" then some "aarch64-linux" else none

theorem native_targets : target "x86_64" = some "x86_64-linux" ∧
    target "aarch64" = some "aarch64-linux" := by decide

theorem executable_path : source ++ "/ccomp" = "/tmp/CompCert/ccomp" := by decide

/-- GCC, the Coq kernel, OCaml and Menhir supply compilation services.
`make all` compiles CompCert's Coq development before OCaml extraction. -/
def script : String := "#!/bin/sh\nset -eu\n" ++
  "export DEBIAN_FRONTEND=noninteractive\n" ++
  "apt-get update\napt-get install -y --no-install-recommends ca-certificates curl make gcc libc6-dev binutils debian-archive-keyring ocaml-nox ocaml-findlib menhir libmenhir-ocaml-dev\n" ++
  "work=$(mktemp -d)\n" ++
  "printf '%s\\n' 'deb [signed-by=/usr/share/keyrings/debian-archive-keyring.gpg] http://deb.debian.org/debian bookworm main' > \"$work/debian.list\"\n" ++
  "bookworm() { apt-get -o Dir::Etc::sourcelist=\"$work/debian.list\" -o Dir::Etc::sourceparts=- \"$@\"; }\n" ++
  "bookworm update\ncd \"$work\"\nbookworm download coq libcoq-stdlib libcoq-core-ocaml\n" ++
  "for package in ./*.deb; do dpkg-deb -x \"$package\" /opt/coq816; done\n" ++
  "export COQBIN=/opt/coq816/usr/bin/ COQLIB=/opt/coq816/usr/lib/ocaml/coq\n" ++
  s!"mkdir -p '{source}'\ncd '{source}'\n" ++
  s!"curl --fail --location --retry 3 --output release.tar.gz '{releaseURL}'\n" ++
  "tar -xzf release.tar.gz --strip-components=1\n" ++
  "case $(uname -m) in\n" ++
  String.join (["x86_64", "aarch64"].map fun m => s!"  {m}) target={(target m).getD ""} ;;\n") ++
  "  *) echo 'Unsupported target' >&2; exit 2 ;;\nesac\n" ++
  "./configure -prefix /usr/local \"$target\"\n" ++
  "make -j2 all\nmake install\n"

def bytes := script.toUTF8.data.toList
theorem emitted_build (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end CompileCompcert
