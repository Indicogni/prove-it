<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-21-04 Vocabulary findings on a learner definition that failed to elaborate

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (engine owner). Not blocking. Recorded 2026-12-01 by the 21-04 lesson builder.

## Evidence

Learner walk on a scratch copy (`.prove-out/scratch/21-04/course`, patched with the rows of `DECISIONS/open-21-registry.md`), item `21-04-ex1`, with the plausible wrong answer `total := by omega` (the proof field's sum not brought into the context):

```text
elaborated: 1 error (line 27: omega could not prove the goal:)
…
goal not met: expected pass, got an error in your file (omega failed, see above)
  axioms: not checked: `shift` (line 25) has an error (see above), …
  vocabulary: `Split.shift` uses `Lean.Name`, not in this exercise's vocabulary (allowed: `Split`, logic and arithmetic) (line 25, Split.shift)
  vocabulary: `Split.shift` uses `Lean.Name.anonymous`, …
  vocabulary: `Split.shift` uses `Lean.Name.str`, …
  vocabulary: `Split.shift` uses `Lean.Name.num`, …
```

The same four lines appear for the wrong answer with a plain `if d ≤ s.stable` (no name on the proof). The `Lean.Name.*` constants come from the synthetic `sorryAx` term that error recovery puts in place of the failed proof, not from anything the learner wrote.

## What the chapter does now

Nothing; the first error line is the one the lesson teaches (`omega` fails), and the item's verdict is right. The four extra lines may make a learner think `Name` is something they wrote.

## Request

In check 11 (vocabulary), skip a learner definition that has an elaboration error, as the axiom check already does ("not checked: … has an error"), or drop the constants that only an error-recovery `sorryAx` introduces.

## Engine owner resolution (branch fixes, 2026-12-02)

Resolved in `tools/Grade/Vocabulary.lean`: a learner definition with an elaboration error is skipped (its error and `sorry` report it), the arguments of `sorryAx` are never read, and generated auxiliaries (`.match_<n>`, `_sparseCasesOn_<n>`, `_proof_<n>`, `_unary`, `eq_<n>`) are followed as part of the definition that reaches them.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Done (check 11 skips errored definitions and follows auxiliaries). No engine item open.
