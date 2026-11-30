#!/bin/sh
# Red-team round 1 (engine lens) harness.
# usage: run.sh <attempt-dir>     the attempt dir holds item.txt (item id) and the learner .lean file(s)
# Copies the planted course to a scratch dir, drops the attempt's .lean files into the item folder,
# runs ./prove check on it and prints the output and the exit code.
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
REPO=$(cd "$HERE/../../../.." && pwd)
A=$(cd "$1" && pwd)
ITEM=$(cat "$A/item.txt")
SCR=${RT_SCRATCH:-${TMPDIR:-/tmp}/prove-rt-r1}/$(basename "$A")
rm -rf "$SCR"; mkdir -p "$SCR"
cp -r "$REPO/tools/selftest/course/." "$SCR/"; rm -rf "$SCR/.prove-out"
case $ITEM in
  05-gate) DIR=chapters/05-selftest/gate ;;
  05-01-ex1) DIR=chapters/05-selftest/exercises/01-ex1-and-swap ;;
esac
for f in "$A"/*.lean; do [ -e "$f" ] && cp "$f" "$SCR/$DIR/"; done
[ -x "$A/prep.sh" ] && "$A/prep.sh" "$SCR" "$DIR"
shift
cd "$SCR"
"$REPO/prove" --root "$SCR" --no-color check "$ITEM" "$@"
echo "exit=$?"
