<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-22 Construct and tactic rows chapter 22 needs

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (integrator: schedule rows and the matching `chapter.json` lists; engine owner: registry demos). Not blocking for 22-01 to 22-04 once the workaround below is used; blocking for the graded practice of the experimental lesson 22-05 only. Recorded 2026-12-01 by the chapter 22 lead.

## Evidence

Policy spike on a scratch copy (`.prove-out/scratch/ch22-lead/course`, an rsync of the repository; deleted after the run). A trial Core item for 22-03 holds the chapter's language (`chapters/22-hoare-triples/demos/TinyLang.lean`, blocks L, H, W) as supplied text and the proof of a loop triple in its GAP. `./prove --root <copy> check 22-03-ex2 --reference`:

```text
goal not met: expected pass, got 1 failed check
  policy: `decide_eq_true_eq` is a real library name, but it is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced (line 185, PeakSpike.peak_correct)
```

Every other tactic and constant of that proof passed check 12 (`seq_rule`, `triple_of_wp`, `loop_rule` are the file's own; `Nat.le_refl`, `omega`, `split`, `next`, `by_cases`, `refine`, `obtain`-style patterns are introduced). A second trial item for 22-01, where the learner writes a program in a definition GAP, was refused for leading-dot constructor syntax:

```text
  policy: `.seq` is not part of the course yet, so it cannot be used here (construct `dotIdent`); write the full name `SwapSpike.Cmd.seq` instead of `.seq` (line 60, SwapSpike.swap)
```

The chapter follows chapter 05's convention instead of asking for `dotIdent`: every program and pattern writes `Cmd.seq`, `Cmd.assign`, `Cmd.ite`, `Cmd.loop`, `Cmd.skip` in full (the demos already do).

Chapter 22's demos that rely on these names: `demos/CheckCards.lean` (the `#check` card of `decide_eq_true_eq`), `demos/FeeBoundWrong.lean` and `demos/WeakPostcondition.lean` (`simp only [charge, wp, decide_eq_true_eq]`), `demos/VcgenLoop.lean`, `demos/ContractCheck.lean`, `demos/ContractPure.lean`, `demos/MvcgenLegacy.lean` (22-05).

## What the chapter does now

- 22-02 to 22-04 worked examples may show `simp only [wp, decide_eq_true_eq]` (it turns the `decide (…) = true` that a condition carries back into the condition). Until the row lands, reference solutions avoid the name: `simp only [wp]`, then `split`, then `next h => simp at h` or `by simpa using h` where the condition is needed. Lessons write the name in a code span, not `{{name …}}`, until the row lands.
- 22-05 is experimental (`track: mastery`, on no path). Its demos use `vcgen`, the `Std.WP` triple notation and contracts freely (demos are not policy-checked). Its graded practice cannot pass check 12 until `vcgen` has a registry entry; the 22-05 builder ships the items with the restore step below, or makes them read-the-state items whose answers come from the pinned demos.

## Request

| Lesson | Kind | Item | Note |
|---|---|---|---|
| 22-02 | construct (library constant) | `decide_eq_true_eq` | `#check` card in `demos/CheckCards.lean` |
| 22-05 | tactic (core) | `vcgen` | needs `import Std.WP`; experimental, version-scoped; its config items are denied; the `invariants` clause and `with`/`all_goals grind` are the forms the lesson uses |
| 22-05 | construct | the `Std.WP` triple notation `⦃ P ⦄ x ⦃ Q ⦄` (`Std.WP.tripleNotation`) | after `open Std.WP` |
| 22-05 | construct | `ensures` contract clause (and `requires`, which the lesson names) | `:::deeper` only; may stay reading-only |
| 22-05 | construct (library constant) | `List.sum` | the loop's postcondition in `demos/VcgenLoop.lean` |

The experimental lesson is never on a core path (AUTHORING §4.2, §12.10), so these rows introduce nothing on any path; they let check 12 accept 22-05's own items.

## Restore step, once the rows land

1. Add `constructs: [decide_eq_true_eq]` to 22-02's front matter and `chapter.json` entry in the same change as the schedule row (split-check).
2. Replace the workaround in 22-02 to 22-04 references with `simp only [wp, decide_eq_true_eq]` where it reads better; write `{{name decide_eq_true_eq}}` in prose.
3. Rerun `./prove check chapters/22-hoare-triples --reference`; append "Chapter applied" here and a line to `AUDIT-LOG/22.md`.

## 22-05 builder note (2026-12-02)

22-05 ships no Warm-up or Core: the `vcgen` row has not landed. In their place it ships a read-the-state item, `22-05-st` (answers from the pinned states of `demos/VcgenLoop.lean`; its proofs use only `simp` and `exact`), and the chapter's Stretch, `22-05-ex3` (`vcgen`, ungraded, version-scoped). Both also wait on a policy for a lesson on no path: `DECISIONS/open-22-05-experimental-lesson.md` §1. When the `vcgen` row lands, a Warm-up and a Core for 22-05 can be added (a count loop and a bounded sum, as the brief planned); record that in `AUDIT-LOG/22.md`.

## Engine owner resolution (branch fixes, 2026-12-02)

Engine part: `vcgen` registered (tactic registry, demo region in `tools/registry/core/Tactics.lean`, schedule entry at 22-05). Its kind is recorded as `Lean.Parser.Tactic.vcgenMacro`: the worker records a `tactic_alt` of another package as the kind it stands for. The triple notation and contracts sit in supplied statements, which check 12 does not police; `List.sum` has its 20-05 row. 22-05-ex3 passes `--reference` with `goal = "pass"`. The 22-02 row for `decide_eq_true_eq` is the integrator's.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Engine part done (`vcgen` registered). No engine item open.
