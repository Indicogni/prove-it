<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-06 The verdict line of an `either` item names an unrelated refuted slot

Status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open question (owner: engine, `Common.Outcome` `Observed.describe`). Not blocking. Recorded 2026-12-01 by the chapter 06 gate builder.

## Evidence

Gate 06 mutant M5 (`solutions/chapters/06-quantifiers/gate/mutants/M5/Alternations.lean`) edits the statement of `always_smaller` (adds `0 < n →`) and proves it. On a scratch copy with the pending rows of `DECISIONS/open-06-integrator-requests.md` simulated, `./prove check --gate 06` prints:

```text
goal not met: expected pass, got refuted every_list_has_member_neg
  overlay: you edited line 26, outside the gaps; only GAP regions are yours. …
  statement-lock: statement was changed: expected `∀ (n : Nat), ∃ m, m < n`, found `∀ (n : Nat), 0 < n → ∃ m, m < n` …
```

The detail lines are right. The summary "got refuted every_list_has_member_neg" names a slot of pair 3, which the mutant did not touch and which passes; the twin's M5 shows the same shape ("got refuted always_fixed_neg"). A learner reads the summary first and may look in the wrong pair.

## What the chapter does now

Nothing to work around: the item fails for the right reason, and the gate README tells learners to read which check and which theorem the report names.

## Request

When an `either` item fails a non-`either` check, describe the outcome by that check (as for other items, "got 2 failed checks"), or name the slot the failing check is about.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **Request:** **Resolved.** An `either` item that fails another check prints "got N failed checks", never "refuted <slot>" (`Prove.renderText`).
