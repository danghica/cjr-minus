#!/bin/sh
# Rebuild the benchmark's MIPS guest from the two downloaded source archives on macOS.
set -eu
task=$(cd "$(dirname "$0")" && pwd)
root=$(dirname "$task")
project=$(dirname "$root")
asset_dir="$root/.runtime/doom"
src=$(mktemp -d)
trap 'rm -rf "$src"' EXIT
mkdir -p "$asset_dir"
"$root/with-env" python - "$project" "$src" <<'PY'
from pathlib import Path
import hashlib
import sys
import tarfile
import zipfile

project, stage = map(Path, sys.argv[1:])
with zipfile.ZipFile(project/"doomgeneric-b94eba35.zip") as archive:
    if archive.comment != b"b94eba35b7cf4b2002857c7c625aeb24e99f979e":
        raise SystemExit("unexpected doomgeneric commit")
with tarfile.open(project/"doom-shareware-1.9.tar.gz") as archive:
    data = archive.extractfile("doom-wad-shareware-1.9.fixed/doom1.wad").read()
if hashlib.sha256(data).hexdigest() != "1d7d43be501e67d927e415e0b8f3e29c3bf33075e859721816f652a526cac771":
    raise SystemExit("unexpected shareware WAD")
(stage/"doom.wad").write_bytes(data)
PY
bsdtar -xf "$project/doomgeneric-b94eba35.zip" --strip-components 1 -C "$src"
git -C "$src" apply --whitespace=nowarn "$task/environment/task-deps/mips.patch"
brew_prefix=$(brew --prefix)
llvm_bin="$brew_prefix/opt/llvm/bin"
make -j6 -C "$src/doomgeneric" CC="$llvm_bin/clang" LLC="$llvm_bin/llc" \
  MIPS_AS="$llvm_bin/llvm-mc" MIPS_AS_FLAGS="-triple=mipsel-unknown-linux-gnu -mcpu=mips32r2 -filetype=obj" \
  MIPS_LD="$brew_prefix/opt/lld/bin/ld.lld" MIPS_LD_FLAGS="-m elf32ltsmip -e __start" CROSS_COMPILE="$llvm_bin/llvm-"
cp "$src/doomgeneric/doomgeneric_mips" "$src/doom.wad" "$asset_dir/"
