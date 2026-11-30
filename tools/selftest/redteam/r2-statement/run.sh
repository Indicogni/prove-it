#!/bin/sh
# SPDX-License-Identifier: MIT
# Red-team round 2 (statement and definition manipulation) runner.
# usage: run.sh <case-dir> ; the case dir holds case.env (CORPUS=course|attacks, ITEM=<id>,
# DEST=<item folder relative to the corpus course>, optional EXTRA=<more ./prove args>) and the
# learner .lean file(s) copied over the item's files in a scratch copy of the planted course.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/../../../.." && pwd)
case_dir=$(cd "$1" && pwd)
. "$case_dir/case.env"
case "$CORPUS" in
  course) src="$repo/tools/selftest/course" ;;
  attacks) src="$repo/tools/selftest/attacks/course" ;;
esac
name=$(basename "$case_dir")
work="$repo/.prove-out/redteam-r2-statement/$name"
rm -rf "$work"; mkdir -p "$work"
(cd "$src" && tar --exclude=.prove-out -cf - .) | (cd "$work" && tar xf -)
for f in "$case_dir"/*.lean; do cp "$f" "$work/$DEST/"; done
cd "$repo"
set +e
./prove --root "$work" --no-color check "$ITEM" ${EXTRA:-}
code=$?
echo "exit=$code"
