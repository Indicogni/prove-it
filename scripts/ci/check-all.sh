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
# The math package's references, attacks and referenced items run in the `math` CI job; locally,
# run them one at a time with PROVE_MATH_JOBS=1 (`node scripts/ci/gate-attacks.mjs --math`,
# `node scripts/ci/referenced-items.mjs --math`).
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
    -h|--help) sed -n '5,17p' "$0"; exit 0 ;;
    *) echo "check-all: unknown option $arg" >&2; exit 2 ;;
  esac
done

export NO_COLOR=1
failed=""
log=$(mktemp)
trap 'rm -f "$log" "$log.times"' EXIT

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
step "untrusted fixtures (banner, inert)" node scripts/ci/fixture-lint.mjs
step "no answers in checkpoint check.toml comments" node scripts/ci/answer-leak-lint.mjs
step "checkpoint states line-number answers still point at their line" node scripts/ci/checkpoint-lines.mjs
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
step "Evaluation Stepper cross-check (frames by rfl)" node site/tools/evaluation-stepper-lean.mjs --run
step "protected evidence files elaborate" node scripts/ci/evidence-check.mjs
step "audit-tool pinned reports against ./prove axioms and ai-check" node scripts/ci/audit-tool-oracle.mjs
if [ "$quick" = 0 ]; then
  step "every gate, checkpoint, capstone, drill, rep and exercise attack is refused (core)" node scripts/ci/gate-attacks.mjs --core
  step "every item a lesson names passes its reference on policy and axioms (core)" node scripts/ci/referenced-items.mjs --core
fi
step "AI taxonomy and the capstones' tag tables agree" node scripts/ci/taxonomy.mjs --check
step "./prove dev selftest" ./prove dev selftest
site_build() {
  node site/build.mjs --times "$log.times" || return 1
  if ! cmp -s generated/times.json "$log.times"; then
    echo "generated/times.json is stale: run node site/build.mjs --times generated/times.json" >&2
    return 1
  fi
}
step "site build (and generated/times.json is current)" site_build
step "site tests" node --test site/test/*.test.mjs
step "site fixture build" node site/build.mjs --root site/test-fixtures/course --out dist/fixture

if [ -n "$failed" ]; then
  echo "check-all: FAILED:$failed"
  exit 1
fi
echo "check-all: every step passed"
