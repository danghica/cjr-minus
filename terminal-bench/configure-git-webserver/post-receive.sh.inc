#!/bin/bash
set -euo pipefail
publish=false
while read -r old new ref; do
    if [ "$ref" = '@BRANCH@' ]; then publish=true; fi
done
if [ "$publish" = false ]; then exit 0; fi

exec 9>'@PUBLICATION_DIR@/.deploy.lock'
flock -x 9
revision=$(git rev-parse --verify '@BRANCH@^{tree}') || exit 0
snapshot=$(mktemp -d '@PUBLICATION_DIR@/snapshot.XXXXXX')
link="$snapshot.link"
trap 'rm -f "$link"; rm -rf "$snapshot"' EXIT
git archive "$revision" | tar -xf - -C "$snapshot"
chmod 755 "$snapshot"
ln -s "$snapshot" "$link"
mv -Tf "$link" '@DOCUMENT_ROOT@'
trap - EXIT
