<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-09-04 Proposal: give `partial_fixpoint` its own lesson

Status: resolved 2026-12-01 by the owner (DECISIONS/0006 #9): no split now. Not blocking: the lesson meets the build's word limits today. Recorded 2026-12-01 by the chapter 09 fixer, round 2.

## Evidence

Round 2 added what the review asked for in 09-04: a plain explanation of `partial_fixpoint` in the trunk (the definition as an equation `f = body(f)`, guesses improved from "`none` everywhere", fixed point, least fixed point, a monotone body), figure I909, the axiom paragraph unwrapped into the trunk with its `#print axioms` pin, and the three definitions shown before the lab. The REASON was then tightened (the bounded search's chapter 26 aside dropped, the `split at h` paragraph shortened, the `FixpointRule` note cut to one sentence, two feedback sentences merged).

Counts on 2026-12-01, `chapters/09-recursion-and-specs/lessons/04-partial-fuel-and-partial-fixpoint.md`:

| Count | REASON | Core |
|---|---|---|
| The build's counter (`site/lib/lint.mjs`: prose words, inline code and `{{…}}` not counted, folds excluded) | 1,549 | 2,303 |
| The same with each inline code span and substitution counted as one word | 1,669 | 2,329 |

`node site/build.mjs` reports no length warning for the lesson (REASON limit 1,600, core 1,400-2,800). Read the second way, which is closer to what a reader reads, REASON is about 70 words over 1,600. No further cut is possible without compressing the new fixpoint explanation or moving into a fold something the AI item `09-ai1` needs (`partial_correctness` and the `intro f ih k r hk` reading), which §2.7 forbids.

## What the chapter does now

09-04 keeps all three ways in one lesson, within the build's limits. Kleene and Scott stay in `:::from-math`; the least-solution argument for `findFrom_never` and the `Nonempty` axiom case stay in `:::deeper`.

## Proposal

Split 09-04 when the measured median time (§3.4) of 09-04 exceeds 45 minutes, or now if the curriculum owner prefers the reader-word count:

- **09-04 `partial` and fuel:** COMMIT a and b, the `partial` section, fuel, the Collatz budget and the bounded search, figure I63, LAB on `FuelSound`, Core `09-04-ex2`/`ex2m`, read-the-state `09-04-st`.
- **New lesson `partial_fixpoint`:** the fixpoint explanation and figure I909, `FixpointEquations`, `FindFirst` and `partial_correctness`, the axiom paragraph, the five-way table, and the AI item `09-ai1`; it needs its own COMMIT, LAB (a Proof Theater on `FindFirst`) and Core pair.

The schedule would move `partial_fixpoint` (constructs of 09-04) to the new lesson, and 09-05 and 09-06 would be renumbered.

**Owner ruling (2026-12-01, `DECISIONS/0006-owner-rulings-spine.md` #9).** Not now. §3.4 stands: 09-04 is split when its measured median core time exceeds 45 minutes. The build's counts are within the limits, and a split would give chapter 09 a seventh lesson, which §4.1 and §3.4 forbid without a move to chapter 10's front or into `CONCEPTS.md`. The content division above is recorded as the preferred shape if a measurement triggers the split.
