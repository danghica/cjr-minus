#!/bin/sh
set -eu
cd '@REPO@'
test "$(git symbolic-ref --quiet --short HEAD)" = '@TARGET@'
test -z "$(git status --porcelain)"
detached=$(git rev-parse --verify '@REFLOG@')
if git merge-base --is-ancestor "$detached" HEAD; then
    exit 0
fi
base=$(git merge-base HEAD "$detached")
test "$(git rev-parse --verify "$detached^")" = "$base"
changes=$(mktemp)
trap 'rm -f "$changes"' EXIT
git diff --name-only --no-renames -z "$base" "$detached" > "$changes"
if [ -s "$changes" ]; then
    git --literal-pathspecs restore --source="$detached" --staged --worktree \
      --pathspec-from-file="$changes" --pathspec-file-nul
    if ! git diff --cached --quiet; then git commit -C "$detached"; fi
fi
