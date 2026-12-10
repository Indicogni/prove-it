<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-06 `names_used` counts a name that the final proof never uses

Status: engine side triaged 2026-12-08, engine requests resolved 2026-12-08 (Mastery pre-flight) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open question (engine). Not blocking. Recorded 2026-12-01 by the chapter 06 fixer (round 1).

## Evidence

`chapters/06-quantifiers/exercises/01-ex2m-every-multiple/check.toml` sets `names_used = { twelve_three = ["multiples_of_multiple"] }`, so that `twelve_three` must use the lemma the learner proved before it. A round-1 reviewer found that a dead line such as `have _unused := multiples_of_multiple` satisfies the check, while the rest of the proof re-proves the fact with `Nat.dvd_trans` and skips the skill. The fixer confirmed it on a scratch copy (chapter 06 rows simulated): `twelve_three` proved by `have _unused := multiples_of_multiple`, `intro n hn`, `exact Nat.dvd_trans (by decide) hn` prints "goal met: pass … tactics within the 06-01 policy".

## What the chapter does now

Nothing changes in the item: the README and hints ask for the lemma, and the kernel accepts both proofs.

## Request

Count `names_used` on the elaborated final term of the theorem (after `have` bodies that are never used are dropped), not on the syntax, so that a name mentioned only in a dead `have` does not count.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **Request:** **Deferred, with an estimate.** Counting `names_used` on the elaborated term (dead `have`s dropped, as check 13 does) means a clean-process check and a request field: about 30 lines. `names_used` is a skill check (honour-system level, §8.6); planned before chapter 20.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- **Resolved 2026-12-08** (the deferred item): `names_used` is counted on the elaborated proof after dead `have`/`let` bindings are removed (`Grade.liveUses`, `GradeReport.uses`, `Grade.skillProblems`; selftest rows 291, 292). See open-23-names-used-dot-notation.
