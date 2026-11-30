<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-05 The constructive-axioms message names `by_cases` without its condition

Status: resolved 2026-11-30 by the engine owner (below). Recorded 2026-11-30 by the chapter 05 fixer, round 2. First noted in `open-05-06-engine-and-site.md` §3.

## Evidence

Under `axioms = "constructive"`, a proof that uses `Classical.choice` fails with "… `by_cases`, `Classical.em`, `Classical.byContradiction` and `by_contra` bring it in. Prove it constructively, by cases on the hypotheses you have". Lesson 05-06 teaches that whether a case split costs the axiom depends on the proposition: `by_cases h : a ∣ b` uses the decision procedure for divisibility and adds no classical axiom (`demos/AxiomFootprint.lean`, `examples/DecidedSplit.lean`), and `05-06-ex2m` ships exactly that split and passes. The message contradicts the lesson for the one learner most likely to read it.

## What chapter 05 did

The `05-06-ex2m` README adds one sentence: the message names `by_cases` among the moves that bring the axiom in, which holds only for a proposition with no decision procedure.

## Request

Reword both messages to: "`by_cases` on a proposition with no decision procedure, `Classical.em`, `Classical.byContradiction` and `by_contra` bring it in."

## Resolution (engine owner, 2026-11-30)

`tools/Grade/Axioms.lean` now says: "the proof uses classical reasoning (axiom `Classical.choice`), which this exercise does not allow (allowed: propext, Quot.sound): `by_cases` on a proposition with no decision procedure, `Classical.em`, `Classical.byContradiction` and `by_contra` bring it in. Prove it constructively, by cases on the hypotheses you have". The other message, in `tools/Prove/Refine.lean`, names only the tactics the policy refused in the same declaration ("`grind` (not available yet, see above) also brings in classical reasoning …"), so it never names `by_cases` in general and is unchanged. Selftest row `variants/47-gate-by-cases-classical` matches the new wording. The `05-06-ex2m` README sentence that explains the old message can go.

## Chapter applied (chapter 05, 2026-11-30)

The `05-06-ex2m` README sentence is removed. Nothing is committed.
