<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-05 The constructive-axioms message names `by_cases` without its condition

Status: open request (engine owner: `tools/Grade/Axioms.lean`, `tools/Prove/Refine.lean`). Recorded 2026-11-30 by the chapter 05 fixer, round 2. First noted in `open-05-06-engine-and-site.md` §3.

## Evidence

Under `axioms = "constructive"`, a proof that uses `Classical.choice` fails with "… `by_cases`, `Classical.em`, `Classical.byContradiction` and `by_contra` bring it in. Prove it constructively, by cases on the hypotheses you have". Lesson 05-06 teaches that whether a case split costs the axiom depends on the proposition: `by_cases h : a ∣ b` uses the decision procedure for divisibility and adds no classical axiom (`demos/AxiomFootprint.lean`, `examples/DecidedSplit.lean`), and `05-06-ex2m` ships exactly that split and passes. The message contradicts the lesson for the one learner most likely to read it.

## What chapter 05 did

The `05-06-ex2m` README adds one sentence: the message names `by_cases` among the moves that bring the axiom in, which holds only for a proposition with no decision procedure.

## Request

Reword both messages to: "`by_cases` on a proposition with no decision procedure, `Classical.em`, `Classical.byContradiction` and `by_contra` bring it in."
