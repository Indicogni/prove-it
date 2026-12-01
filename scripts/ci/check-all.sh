#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Indicogni LLC
#
# Everything the integrity, proofs and site workflows run that needs no download, in one local
# command (AUTHORING §11). Run it before you push.
#
#   scripts/ci/check-all.sh            every step; exit 1 if any step failed
#   scripts/ci/check-all.sh --quick    skip `./prove check --all` and the generated-data checks
#                                      (facts, gen, labs)
#
# Needs lake and lean on PATH (scripts/get-tools.sh) and Node 20 or newer. Each step prints its
# own output; a summary at the end lists the steps that failed.
set -u

root=$(cd "$(dirname "$0")/../.." && pwd)
cd "$root" || exit 2
quick=0
for arg in "$@"; do
  case "$arg" in
    --quick) quick=1 ;;
    -h|--help) sed -n '5,13p' "$0"; exit 0 ;;
    *) echo "check-all: unknown option $arg" >&2; exit 2 ;;
  esac
done

export NO_COLOR=1
failed=""
log=$(mktemp)
trap 'rm -f "$log"' EXIT

step() { # step <name> <command…>
  name=$1; shift
  echo "== $name"
  if "$@"; then echo "-- ok: $name"; else echo "-- FAILED: $name"; failed="$failed
  $name"; fi
}

lake_build() {
  lake build >"$log" 2>&1
  code=$?
  tail -n 3 "$log"
  if grep -E '^(warning|⚠)' "$log"; then echo "lake build printed warnings" >&2; return 1; fi
  return $code
}

step "split-check (data files agree)" node scripts/ci/split-check.mjs
step "DECISIONS.md index" node scripts/ci/decisions-index.mjs --check
step "workflow lint" node scripts/ci/workflow-lint.mjs
step "lake build (no warnings)" lake_build
if [ "$quick" = 0 ]; then
  step "./prove check --all" ./prove check --all
  step "./prove dev tactics --check" ./prove dev tactics --check
  step "./prove dev constructs --check" ./prove dev constructs --check
  step "./prove dev facts --check" ./prove dev facts --check
  step "./prove dev facts --only engine --check" ./prove dev facts --only engine --check
  step "./prove dev gen --check" ./prove dev gen --check
  step "./prove dev labs --check" ./prove dev labs --check
  step "./prove dev vacuity --all (the vacuity guard, §7.10)" ./prove dev vacuity --all
fi
step "Truth Table cross-check (verdicts by decide)" scripts/ci/truth-table-check.sh
step "Quantifier Game cross-check (verdicts by decide)" scripts/ci/quantifier-game-check.sh
step "./prove dev selftest" ./prove dev selftest
step "site build" node site/build.mjs
step "site tests" node --test site/test/*.test.mjs
step "site fixture build" node site/build.mjs --root site/test-fixtures/course --out dist/fixture

if [ -n "$failed" ]; then
  echo "check-all: FAILED:$failed"
  exit 1
fi
echo "check-all: every step passed"
