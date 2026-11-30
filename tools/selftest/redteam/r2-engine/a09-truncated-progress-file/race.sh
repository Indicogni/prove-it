#!/bin/sh
# Real race for a09: 8 loops of fast `prove check` runs on one course (a Latin-1 learner file is
# answered without starting Lean, so each run is mostly the progress.json read-modify-write).
# Counts runs that failed with "progress.json is not JSON".
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
REPO=$(cd "$HERE/../../../../.." && pwd)
SCR=${RT_SCRATCH:-${TMPDIR:-/tmp}/prove-rt-r2}/a09-race
rm -rf "$SCR"; mkdir -p "$SCR"
cp -r "$REPO/tools/selftest/course/." "$SCR/"; rm -rf "$SCR/.prove-out"
printf 'caf\351\n' > "$SCR/chapters/05-selftest/exercises/01-ex1-and-swap/AndSwap.lean"
printf 'caf\351\n' > "$SCR/chapters/05-selftest/gate/DeMorgan.lean"
B=$REPO/.lake/build/bin/prove
for j in 1 2 3 4 5 6 7 8; do
  ( k=0; while [ $k -lt 40 ]; do
      if [ $((j % 2)) = 0 ]; then I=05-gate; else I=05-01-ex1; fi
      "$B" --root "$SCR" --no-color check $I >/dev/null 2>>"$SCR/err$j.txt"; k=$((k + 1)); done ) &
done
wait
echo "runs that hit a broken progress.json: $(cat "$SCR"/err*.txt | grep -c 'is not JSON')"
cat "$SCR"/err*.txt | sort | uniq -c | cut -c1-250 | head -5
