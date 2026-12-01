#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Indicogni LLC
#
# The Quantifier Game cross-check (AUTHORING §7.13, Tier B): the truth value the browser lab
# computes for every shipped statement (labs/models/quantifier-game/**.json) becomes a Lean
# `example` closed by `decide` (site/tools/quantifier-game-lean.mjs), and the pinned Lean
# elaborates the file. A wrong verdict, a statement the lab cannot parse, or a model with problems
# fails the step. scripts/ci/check-all.sh runs it.
#
#   scripts/ci/quantifier-game-check.sh [--root <course>]
#
# Needs Node 20 or newer and lake on PATH (the course's lean-toolchain pins the Lean it runs).
set -u

root=$(cd "$(dirname "$0")/../.." && pwd)
course=$root
if [ "${1:-}" = "--root" ] && [ -n "${2:-}" ]; then course=$(cd "$2" && pwd); fi
mkdir -p "$root/.prove-out"
tmp=$(mktemp -d "$root/.prove-out/qg-check.XXXXXX")
trap 'rm -rf "$tmp"' EXIT

if ! node "$root/site/tools/quantifier-game-lean.mjs" --root "$course" >"$tmp/QuantifierGame.lean"; then
  echo "quantifier-game-check: a Quantifier Game model has problems (see above)" >&2
  exit 1
fi
n=$(grep -c '^example ' "$tmp/QuantifierGame.lean")
if [ "$n" -eq 0 ]; then
  echo "quantifier-game-check: no Quantifier Game statements under labs/models/quantifier-game/"
  exit 0
fi
if ! (cd "$root" && lake env lean "$tmp/QuantifierGame.lean"); then
  echo "quantifier-game-check: Lean does not confirm every verdict the lab shows (the messages above name the statement)" >&2
  exit 1
fi
echo "quantifier-game-check: $n verdicts checked by decide on the pinned Lean"
