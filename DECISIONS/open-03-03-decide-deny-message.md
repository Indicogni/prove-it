<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-03-03 A denied `decide` is reported as "introduced in 23-05"

Status: open question (engine owner). Recorded 2026-12-01 by the 03-03 builder. Not blocking: the item grades correctly, only the message is misleading.

## Evidence

`chapters/03-statements-are-types/exercises/03-ex2-status-table/check.toml` sets `tactics_deny = ["decide", "trivial"]`. On a scratch copy with the g1 line replaced by `by decide`:

```sh
./prove --root .prove-out/scratch/03-03/repo check 03-03-ex2
```

prints

```text
goal not met: expected pass, got 1 failed check
  policy: `decide` is not available yet at lesson 03-03: it is introduced in 23-05 (line 18, StatusTable.ok_200)
```

The same walk with `by trivial` in an item that denies `trivial` prints "`trivial` is not allowed in this exercise". Plain `decide` is introduced in 01-05 (`generated/schedule.tactics.json`, key `decide (plain)`). The 23-05 date belongs to the `decide-kernel` row (`decide +kernel`) in `generated/tactics.core.json`. The policy check seems to drop the denied plain row and then match the same syntax against the `+kernel` row.

## What the chapter does now

The item's README says "`decide` and `trivial` are turned off for this item", so a learner who reads it is not misled about why the move is refused. The grading is right: the denied move fails.

## Request

When a tactic is listed in `tactics_deny`, report "`<tactic>` is not allowed in this exercise" before trying other registry rows with the same tactic name. Or match a config-form row only when the config is present, so plain `decide` never matches `decide +kernel`.

## Note, 2026-12-01 (chapter 03 fixer, round 2)

`03-03-ex2` no longer denies any tactic. Its starter now marks `isSuccess` irreducible after the supplied facts `ok_204` and `not_ok_404`, so `by decide`, `by trivial` and `⟨⟨by rfl, by rfl⟩, by rfl⟩` all fail on `table_and_404` by themselves (scratch walks, AUDIT-LOG/03 round 2), and the README's "23-05 … known grader issue" sentence is gone. The engine request stands for any later item that denies plain `decide`; it is listed in `open-03-integrator-requests.md` §1.
