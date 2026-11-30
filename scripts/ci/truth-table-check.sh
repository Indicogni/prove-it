#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Indicogni LLC
#
# The Truth Table cross-check (AUTHORING §7.13, Tier B): every verdict the browser lab computes for
# a shipped formula (labs/models/truth-table/**.json) becomes a Lean `example` closed by `decide`
# (site/tools/truth-table-lean.mjs), and the pinned Lean elaborates the file. A wrong verdict, a
# formula the lab cannot parse, or a model with problems fails the step. scripts/ci/check-all.sh
# runs it.
#
#   scripts/ci/truth-table-check.sh [--root <course>]
#
# Needs Node 20 or newer and lake on PATH (the course's lean-toolchain pins the Lean it runs).
set -u

root=$(cd "$(dirname "$0")/../.." && pwd)
course=$root
if [ "${1:-}" = "--root" ] && [ -n "${2:-}" ]; then course=$(cd "$2" && pwd); fi
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

if ! node "$root/site/tools/truth-table-lean.mjs" --root "$course" >"$tmp/TruthTables.lean"; then
  echo "truth-table-check: a Truth Table model has problems (see above)" >&2
  exit 1
fi
n=$(grep -c '^example ' "$tmp/TruthTables.lean")
if [ "$n" -eq 0 ]; then
  echo "truth-table-check: no Truth Table formulas under labs/models/truth-table/"
  exit 0
fi
if ! (cd "$root" && lake env lean "$tmp/TruthTables.lean"); then
  echo "truth-table-check: Lean does not confirm every verdict the lab shows (the messages above name the formula)" >&2
  exit 1
fi
echo "truth-table-check: $n verdicts checked by decide on the pinned Lean"
