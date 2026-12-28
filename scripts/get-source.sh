#!/bin/bash
# get-source.sh: takes the kernel source of sources.conf from GitHub into $WORK/src, about 1.6 GB.
set -euo pipefail
. "$(dirname "$0")/env.sh"
[ "$(cat "$SRC/.gluur-commit" 2>/dev/null)" != "$COMMIT" ] || exit 0
rm -rf "$SRC"; mkdir -p "$SRC"; cd "$SRC"
# Git checks that everything belongs to this commit. Its own copy is not needed afterwards.
git init -q .; git fetch -q --depth 1 "$REPOSITORY" "$COMMIT"
[ "$(git rev-parse FETCH_HEAD)" = "$COMMIT" ]
git checkout -q FETCH_HEAD; rm -rf .git
echo "$COMMIT" >.gluur-commit
