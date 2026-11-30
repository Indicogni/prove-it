#!/bin/sh
# Generates the learner file: the reference solution with 40000 comment lines (about 3 MB)
# pasted inside GAP g1, e.g. a learner who pasted a long log into a comment.
python3 - "$1/$2/DeMorgan.lean" "$(dirname "$0")/../../../course/solutions/chapters/05-selftest/gate/DeMorgan.lean" <<'PY'
import sys
sol = open(sys.argv[2]).read()
pad = "".join(f"-- pasted log line {i}: the quick brown fox jumps over the lazy dog again and again\n" for i in range(40000))
open(sys.argv[1], "w").write(sol.replace("  constructor\n", pad + "  constructor\n", 1))
PY
