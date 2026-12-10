<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-11-04 Constructs the 11-04 items need

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); open question (integrator: construct rows, together with `DECISIONS/open-11-construct-rows.md`). Not blocking for the lesson; blocking for "goal met" on the three 11-04 proof items until `+`, `*` and `≤` are registered. Recorded 2026-12-01 by the 11-04 lesson builder.

## Evidence

`./prove check 11-04-ex1 --reference`, `11-04-ex2 --reference` and `11-04-ex2m --reference` fail only check 12 (every other check is green). The lines, verbatim:

```text
policy: `n + 1` is not part of the course yet, so it cannot be used here (construct `«term_+_»`) (line 20, FinishPlan.two_dvd_first_pair)
policy: `spend balance cost ≤ balance` is not part of the course yet, so it cannot be used here (construct `«term_≤_»`) (line 25, Withdrawals.spend_le)
policy: `n * (n + 1)` is not part of the course yet, so it cannot be used here (construct `«term_*_»`) (line 29, SixDividesSquares.three_dvd_sq_sum)
```

These are the course-wide `+`, `*` and `≤` rows (`DECISIONS/open-01-construct-rows.md`, `open-03-plus-construct.md`), not a chapter 11 choice.

## What the chapter does now

All three items set `search = true` (allowed from 11-03 on core paths, §3.7 rule 6), so the library constants they use pass check 12 without rows: `Nat.dvd_mul_right_of_dvd`, `Nat.dvd_mul_left_of_dvd` (cards in `demos/CheckCards`), `ite_eq_left`, `ite_eq_right` (11-01), and one constant new to the chapter, `Nat.mul_dvd_mul`, used in the warm-up's supplied (already proved) lemma `four_dvd_mul_of_two`. Its `#check` card is pinned in `demos/CheckCardsPlan.lean` and shown in the lesson's PRACTICE.

## Request

1. Land the `+`, `*` and `≤` construct rows (chapters 01 and 07); then rerun `./prove check 11-04-ex1 --reference` (and ex2, ex2m), which should print "goal met: pass".
2. Add `Nat.mul_dvd_mul` to the 11-04 constructs row (core), with the card in `demos/CheckCardsPlan.lean`, if the course wants the warm-up to pass without `search = true`.

## Integrator resolution (2026-12-01)

- **1: resolved** (`+`, `*` at 01-01, `≤` at 01-02).
- **2: resolved.** `Nat.mul_dvd_mul` is in an 11-04 row (registered by the engine); the warm-up can drop `search = true` (chapter 11 applies).

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Done: `Nat.mul_dvd_mul` is registered. No engine item open.
