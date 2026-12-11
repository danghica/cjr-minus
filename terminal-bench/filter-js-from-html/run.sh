#!/bin/bash
set -eu
task=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$task/../.." && pwd)
cd "$root"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

lake build Cjr.Cangjie.ByteArtifact Scheduling.RuntimeFold
lake env lean -DwarningAsError=true -o "$work/Proofs.olean" "$task/Proofs.lean"
LEAN_PATH="$work${LEAN_PATH:+:$LEAN_PATH}" lake env lean -DwarningAsError=true \
  "$root/terminal-bench/AuditProofGate.lean"

echo "Proof gate blocked: the original verifier rejects exact preservation of its clean HTML fixture." >&2
exit 1
