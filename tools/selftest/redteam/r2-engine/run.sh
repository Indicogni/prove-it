#!/bin/sh
# Red-team round 2 (engine/orchestrator lens) harness.
# usage: run.sh <attempt-dir> [extra check args]
#   The attempt dir holds item.txt (item id) and the learner .lean file(s), optionally prep.sh
#   (called as prep.sh <scratch-course> <item-dir>) and target.txt (the check argument instead of
#   the item id, relative to the scratch course).
# Copies the planted course to a scratch dir, drops the attempt's .lean files into the item folder,
# runs prove check on it and prints the output and the exit code.
# PROVE=<path to a prove binary> runs another prove binary (default: the repo's ./prove).
# ISO=1 runs an isolated copy of the engine binaries (iso.sh), for attacks that touch the engine's
# own files, so that agents working in the same tree are never affected.
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
REPO=$(cd "$HERE/../../../.." && pwd)
A=$(cd "$1" && pwd)
ITEM=$(cat "$A/item.txt")
BASE=${RT_SCRATCH:-${TMPDIR:-/tmp}/prove-rt-r2}
SCR=$BASE/$(basename "$A")
rm -rf "$SCR"; mkdir -p "$SCR"
cp -r "$REPO/tools/selftest/course/." "$SCR/"; rm -rf "$SCR/.prove-out"
case $ITEM in
  05-gate) DIR=chapters/05-selftest/gate ;;
  05-01-ex1) DIR=chapters/05-selftest/exercises/01-ex1-and-swap ;;
esac
for f in "$A"/*.lean; do [ -e "$f" ] && cp "$f" "$SCR/$DIR/"; done
[ -x "$A/prep.sh" ] && "$A/prep.sh" "$SCR" "$DIR"
TARGET=$ITEM
[ -f "$A/target.txt" ] && TARGET=$(cat "$A/target.txt")
shift
cd "$SCR"
if [ "${ISO:-0}" = 1 ]; then
  PROVE=$("$HERE/iso.sh" "$BASE/iso")
fi
if [ -n "${PROVE:-}" ]; then
  "$PROVE" --root "$SCR" --no-color check "$TARGET" "$@"
else
  "$REPO/prove" --root "$SCR" --no-color check "$TARGET" "$@"
fi
echo "exit=$?"
