<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-05 A lint against gate statements proved in lessons

Status: open question (tools owner: site lint and `./prove dev gen`). Recorded 2026-11-29 by the chapter 05 fixer, round 1.

## Evidence

The round-1 review of chapter 05 found that lesson 05-06 printed, in full, two of Gate 05's five theorems: `not_and_of_not_or_not` with the gate's own name, statement and body, and `not_owner_or_not_suspended`, the gate's classical law line for line with renamed atoms. `demos/AxiomFootprint.lean`, which the lesson cites, held both proofs. Two of the five gate items could be copied from the lesson. Nothing in the build noticed.

## What chapter 05 did

Rule applied by hand: no gate statement, renamed or permuted, is proved in full in any lesson, example or demo a lesson cites. 05-06 now shows a constructive law that is not on the gate (`¬(p ∧ ¬p)`), shows the gate laws only as a table with a one-phrase proof idea, and pairs a classical law that is not on the gate (proof by contraposition) for the decided/undecided comparison. `demos/ClassicalStuck.lean` keeps a failed attempt at the classical law, which proves nothing.

## Request

A lint, run by the site build or `./prove dev gen --check`, that fails when a theorem in a lesson fence, an example or a demo cited by a lesson has the same statement as a locked gate or twin theorem, up to renaming of bound variables and of propositional atoms (alpha-equivalence of the elaborated type, after abstracting `Prop`-typed parameters), and that also checks the permutations of hypotheses. The elaborated types are in the worker's declaration records, so the comparison can run on `Expr`s rather than text. A whitelist entry with a reason covers a deliberate exception.
