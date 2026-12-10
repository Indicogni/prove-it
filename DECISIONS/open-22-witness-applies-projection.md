<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-22 `witness_applies` does not see a theorem used through a structure projection

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (engine owner). Not blocking: the chapter 22 gate, twin, review and AI item ship their witnesses without `witness_applies`. Recorded 2026-12-02 by the chapter 22 gate builder.

## Evidence

Chapter 22's triples are a structure, `structure Triple (P : σ → Prop) (c : Cmd σ) (Q : σ → Prop) : Prop where holds : …` (`chapters/22-hoare-triples/demos/TinyLang.lean`, block H; the lead keeps it a structure so that `apply seq_rule` and `apply loop_rule` work). A witness for a triple therefore applies the theorem through its field: `peak_correct.holds 100 s₀ s₁ (by decide) (by decide)`, whose head constant is `Peak.Triple.holds`, with `peak_correct` as its first explicit argument.

On a scratch copy, with `witness_applies = { peak_run_witness = "peak_correct" }` added to `chapters/22-hoare-triples/gate/check.toml`, `./prove --root <copy> check 22-gate --reference` prints:

```text
goal not met: expected pass, got 1 failed check
  witnesses: the witness `peak_run_witness` must apply `peak_correct` to values and to proofs of its hypotheses, so that it shows those hypotheses can hold together (it is built from `Peak.Triple.holds`); write it as `peak_correct …` (peak_run_witness)
```

`Grade.proofHead?` (`tools/Grade/Witness.lean`) unfolds `by` blocks, `id`, `let`, `fun` binders and beta-redexes, but stops at the projection function.

## What the chapter does now

Every chapter 22 witness for a triple is written as an application of the locked theorem's `holds` field to one finished run (a start state that meets the precondition, the final state, and `by decide` for the precondition and for the run), and `check.toml` lists it in `witness` without `witness_applies`:

- `solutions/chapters/22-hoare-triples/gate/Hidden.lean`: `peak_run_witness`;
- `solutions/chapters/22-hoare-triples/gate/twin/Hidden.lean`: `findIdx_run_witness`, `findIdx_absent_witness`;
- `chapters/22-hoare-triples/review/BudgetGuard.lean`: `spend_witness`;
- `chapters/22-hoare-triples/ai/1-false-precondition/RefundContract.lean`: `refund_capped_witness`.

All five sit outside the learner's regions (hidden fragment or supplied text), so a bare `decide` cannot replace them; the gap is only that the grader does not confirm it.

## Request

In `proofHead?`, when the head is a structure projection function (`Lean.Environment.getProjectionFnInfo?` returns some) applied to at least `numParams + 1` arguments, continue with the structure argument (`args[numParams]`). Then `witness_applies = { peak_run_witness = "peak_correct" }` accepts `peak_correct.holds …` and still refuses a bare `decide`. A selftest variant beside `114-witness-applies-bare-term` would pin both.

## Restore step, once it lands

Add `witness_applies` for the five witnesses above (gate: `{ peak_run_witness = "peak_correct" }`; twin: `{ findIdx_run_witness = "findIdx_correct", findIdx_absent_witness = "findIdx_correct" }`; review: `{ spend_witness = "spend_within_budget" }`, once the review has `locked` again (DECISIONS/open-20-review-statement-lock.md); AI item: `{ refund_capped_witness = "refund_capped" }`), rerun `./prove check <ID> --reference` for each, and append "Chapter applied" here.

## Engine owner resolution (branch fixes, 2026-12-02)

Resolved in `tools/Grade/Witness.lean` (`appliedHead?`): `witness_applies` looks through a structure projection whose major argument is the theorem (`(thm …).holds`, `.1`), `Iff.mp`/`Iff.mpr`, `Eq.mp`/`Eq.mpr`, `Eq.symm` and `Eq.trans` to their first explicit argument. The items may carry `witness_applies` again.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Done (`Grade.appliedHead?`). No engine item open.
