<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-03-03 A denied `decide` is reported as "introduced in 23-05"

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open question (engine owner). Recorded 2026-12-01 by the 03-03 builder. Not blocking: the item grades correctly, only the message is misleading.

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

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **Request:** **Resolved (canonical).** A tactic in `tactics_deny` (or `tactics_deny_by_name` for its theorem) also refuses the forms of its kind that differ from it only in config items, before any other row is tried: `decide` denies `decide +kernel` (while a denied `simp` still leaves `simp only`, which chapter 10 relies on), and the line reads "`decide` is not allowed in this exercise" (`Grade.tacticProblem`; selftest row 231).

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Nothing engine-side open (checked 2026-12-08): every engine item of this file has its 2026-12-01 resolution above, none deferred; the "open (engine owner)" of the status line predates it.
