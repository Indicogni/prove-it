<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-engine-ceiling-phase5 The engine passes 17,000 lines with the Phase 5 fixes

Status: open: "Options", owner, a second raise of the ceiling needs the owner's ruling. Recorded 2026-12-09 by the engine owner (Phase 5 fixes round); the round is in `AUDIT-LOG/engine.md`.

## Evidence

The ceiling is 17,000 lines (`DECISIONS/0000-owner-rulings.md`, addendum 2026-12-01), measured with `find tools -name '*.lean' -not -path 'tools/selftest/*' -not -path 'tools/registry/*' | xargs wc -l`. The last count before this round was 16,423. After the 28 accepted Phase 5 engine items it is about 17,090 (another session's engine edits in the same tree are included). The largest additions: the memory fix and `./prove doctor`'s graded Mathlib check (about 90 lines), check 12's routes and deprecated aliases (about 70), the copy detection for single files (about 55), `./prove next` with gates and gaps (about 50), the narrow-import advice (about 55), the `#guard a == b` values and `-- @msg` (about 60).

The addendum says learner-facing features and grader soundness take priority over the line budget, and schedules a consolidation pass after Release 3. Every item of this round was accepted as learner-facing.

## Deferred because of the ceiling

Check 12's "list up to three introduced names whose conclusion has the same head symbol" (Phase 5 item on policy refusals, part 3): the worker would record the head of each library constant's conclusion (`WConstant.head`), and the registry the heads of its constants (`dev constructs`), about 70 lines and a regeneration of `generated/constructs.*.json`. The routes table (`Grade.nameRoute`) covers every name the Phase 5 walks met.

## Options

1. Raise the ceiling to 17,500 for Release 3 and keep the consolidation pass after it (the addendum's order).
2. Hold at 17,000: the engine owner removes about 100 lines first (candidates: the three copies of the raw-log reading in `Prove.Dev.Selftest`, the per-file `Text` helpers that `Common.Text` already has, and the duplicated registry lookups in `Prove.Check` and `Grade.Policy`).

## Recommendation

Option 1, with the head-symbol suggestions built in the consolidation pass, when the registry carries types for other reasons too.
