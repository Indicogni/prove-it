<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-44 Lessons 44-03 and 44-04 are split candidates after the stage IV Core redesign

Status: reopened for a timed pilot (fixer round 3, 2026-12-09), with the persona finding below as evidence; no split until the pilot and an owner exception to the five-lesson cap of AUTHORING §4.1. Resolved without a split in round 2. Filed 2026-12-08 by the chapter 44 fixer, round 1.

## Evidence

Round 1 made the Core items of 44-03 and 44-04 blank-page tasks (stage IV, AUTHORING §3.3): the READMEs and GAP comments no longer hand over the algorithm, and `44-04-ex2` now asks for a tactic that proves the closed hook and names a falsifying row. The authored Core minutes were re-estimated from the fixer's walks on a scratch copy: `44-03-ex2` and `44-03-ex2m` 30, `44-04-ex2` 40, `44-04-ex2m` 35 (they were 8). `node site/build.mjs` then reports the reading-time floor of 44-03 as 63 minutes and of 44-04 as 67. Both exceed the 45-minute cap, and the build refuses a `minutes` value above 45, so both lessons are stamped 45 and the build warns that each is below its floor.

## What the chapter does now

The `minutes` fields carry the cap, 45, and the floor warning stays visible in the build. No lesson was split: a split renumbers lessons, recall ids and redirects across the chapter and its gate, and needs the owner's choice of where the cut goes.

## Request

Decide after a timed pilot walk. Candidate cuts: 44-03 into "a tactic's life" (holes, `assign`, `replaceMainGoal`, `withMainContext`) and "search tactics" (`hyp`, `split_and`, `elab_rules`, the limits of search); 44-04 into "reflection by hand" (data, decider, soundness, `rfl`) and "the reflective tactic" (reader, tactic, closed form, refusal message). The chapter cap of §4.1 has room for one more lesson only if 44-05 stays as it is.

## Resolution (fixer round 2, 2026-12-09)

A split is not available: Mastery chapters are capped at five lessons (AUTHORING §4.1), chapter 44 has five, and §3.4 says a split that breaks the cap moves material into folds or `CONCEPTS.md`. Round 2 did that and cut the Cores back:

- **44-04.** The Core `44-04-ex2` is the open-form job only (the lesson's `decide_prop`, with `Lean.Meta.check` before the comparison and a plain `throwError`); the closed form and the row-naming refusal moved to a new Stretch, `44-04-ex3`, off the clock. `44-04-ex2m` gets the supplied `reifySides`, so the shared atom table is no longer the learner's job. Both Cores are stamped 18 minutes. In the lesson, the lemma-by-lemma proof of `sound`, the kernel's refusal of `trust_taut`, the binder step and the atom-table examples moved into `:::deeper` folds, and `CONCEPTS.md` "More from the lesson" holds the structural-recursion note. The build's floor is now 45 for 44-04 (3,000 on-clock words at 200 a minute = 15, two commits, practice 23, EXPLAIN IT 5), and REASON is 1,376 words.
- **44-03.** The Cores keep one goal shape each (`hyp_and` on plain `∧`; `dvd_close` on `a ∣ a * c`) and are stamped 15 minutes; `Both` is left to the Stretch's `glue`. The `syntax`/`elab_rules` section and the gcd tactic's code moved into `:::deeper` folds. Floor 45 (2,990 words = 15, two commits, one lab, practice 20, EXPLAIN IT 5); REASON 1,426 words.

Both `minutes` fields stay 45. These are authored estimates from the fixer's walks; the cap binds measured time, so the pilot decides.


## Reopened (fixer round 3, 2026-12-09)

**Evidence.** A persona review (accepted, major) counted the `constructs` of the five lessons: 44-01 listed 25, 44-02 16, 44-03 18, 44-04 13 (the review counted 23, 15, 15 and 13), against 0 to 3 in chapters 42, 43 and 45. Most are library constants, which do not count toward the six of AUTHORING §3.7 rule 1, so no rule is broken; but about 66 metaprogramming API names in four lessons is the steepest load on any path, and round 2 met the 45-minute floors of 44-03 and 44-04 by moving material into folds and cutting the Cores, not by measuring.

**What round 3 did without a sixth lesson.**

- 44-01 no longer introduces `Lean.Expr.bvar`, `Lean.Expr.fvar`, `Lean.Expr.sort`, `Lean.Core.CoreM` or `Lean.Elab.Term.TermElabM` (front matter, `chapter.json`, the 44-01 row of `generated/schedule.constructs.json`): 25 → 20. The REASON table lists the four constructors the exercises write (`const`, `app`, `lam`, `forallE`); `bvar` and `sort` are read in printouts, `fvar` and `sort` are glossed in the deeper fold "The constructors this lesson skipped", and the four-layer stack (`ReaderT`, `StateRefT'`, the four `#print`s, the `CoreM` lift) moved to a new deeper fold "The whole stack". `Lean.Expr.sort` moved to the 44-04 row (13 → 14), where `Expr.sort Level.zero` is first written.
- 44-03's Cores supply a read-only tactic skeleton (`withMainContext`, `getMainGoal`, the check, `assign`, `replaceMainGoal`); the learner writes one function the skeleton calls (`fromHyp` in 44-03-ex2, `dvdCandidate` in 44-03-ex2m). Both Cores are stamped 12 minutes; 44-03 is stamped 43, its build floor.

**Request.** Time 44-01, 44-03 and 44-04 in the first pilot that reaches chapter 44. If a median core time exceeds 45 minutes, the candidate cuts above stand, and a sixth lesson needs the owner's exception to §4.1 (the cap of five Mastery lessons); otherwise close this entry with the measured times.
