#!/bin/sh
# Red-team round 3 (kernel / trust-base lens) harness.
# Usage: run.sh <case-dir> [extra prove args]
# A case dir holds `item` (one line: 05-gate or 05-01-ex1), optionally `course` (repo-relative
# corpus course), and the learner .lean file(s) to drop into the item folder.
# Copies the planted course to a scratch dir, overlays the case files, runs ./prove check.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/../../../.." && pwd)
case=$(cd "$1" && pwd); shift
name=$(basename "$case")
scratch=${SCRATCH:-/tmp/claude-1000/r3-kernel}/$name
rm -rf "$scratch"; mkdir -p "$scratch"
course=tools/selftest/course
[ -f "$case/course" ] && course=$(cat "$case/course")
(cd "$repo/$course" && tar --exclude=.prove-out -cf - .) | (cd "$scratch" && tar xf -)
item=$(cat "$case/item")
case $item in
  05-gate) dest="$scratch/chapters/05-selftest/gate" ;;
  05-01-ex1) dest="$scratch/chapters/05-selftest/exercises/01-ex1-and-swap" ;;
  *) echo "unknown item $item"; exit 2 ;;
esac
for f in "$case"/*.lean; do cp "$f" "$dest/"; done
cd "$repo"
set +e
./prove --root "$scratch" --no-color check "$item" "$@"
echo "exit=$?"
