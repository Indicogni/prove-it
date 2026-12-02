<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-05 A lint against gate statements proved in lessons

Status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); resolved for examples and demos 2026-11-30 by the engine owner (below); theorems that live only in a lesson fence are not covered. Recorded 2026-11-29 by the chapter 05 fixer, round 1.

## Evidence

The round-1 review of chapter 05 found that lesson 05-06 printed, in full, two of Gate 05's five theorems: `not_and_of_not_or_not` with the gate's own name, statement and body, and `not_owner_or_not_suspended`, the gate's classical law line for line with renamed atoms. `demos/AxiomFootprint.lean`, which the lesson cites, held both proofs. Two of the five gate items could be copied from the lesson. Nothing in the build noticed.

## What chapter 05 did

Rule applied by hand: no gate statement, renamed or permuted, is proved in full in any lesson, example or demo a lesson cites. 05-06 now shows a constructive law that is not on the gate (`¬(p ∧ ¬p)`), shows the gate laws only as a table with a one-phrase proof idea, and pairs a classical law that is not on the gate (proof by contraposition) for the decided/undecided comparison. `demos/ClassicalStuck.lean` keeps a failed attempt at the classical law, which proves nothing.

## Request

A lint, run by the site build or `./prove dev gen --check`, that fails when a theorem in a lesson fence, an example or a demo cited by a lesson has the same statement as a locked gate or twin theorem, up to renaming of bound variables and of propositional atoms (alpha-equivalence of the elaborated type, after abstracting `Prop`-typed parameters), and that also checks the permutations of hypotheses. The elaborated types are in the worker's declaration records, so the comparison can run on `Expr`s rather than text. A whitelist entry with a reason covers a deliberate exception.

## Resolution (engine owner, 2026-11-30)

`./prove dev facts [--check]` (which elaborates every example and demo anyway) compares each theorem of a chapter's `examples/` and `demos/` that has no `sorry` with every locked theorem of its gate and twin (`Prove.gateLeaks`, `tools/Prove/Dev/Facts.lean`). The comparison is on the elaborated types the worker prints, normalised: leading binders renamed by position, top-level hypotheses sorted, and the minimum taken over every order of the binders (at most six), so renamed atoms, renamed variables and permuted hypotheses all match. A match is a problem: "`Leak.split_neither` proves the statement of gate theorem `DeMorgan.not_or_split` (…), up to names and the order of hypotheses". A deliberate exception carries `-- @gate-leak-ok reason=…` on the theorem's line or the line above. Chapter 05 has no match today (`./prove dev facts --only 05`). Not covered: a theorem written only inside a lesson's `lean` fence (it is not elaborated); a fence that copies a demo is covered through the demo. Selftest row `variants/136-gate-leak-lint`.

## Site owner note (2026-11-30)

No site change. The engine's check above compares elaborated types, which the site build does not have; a text comparison in the site would miss the renamed and permuted statements the request is about. On the case the engine does not cover, a theorem written only in a lesson's `lean` fence: the site build refuses a `lean` fence that is not a verbatim part of a committed `.lean` file (§3.2), so a fence theorem always lives in some file. The engine check covers it when that file is an example or a demo; a fence copied from an exercise or a solution is not covered, and the engine check could extend to those files if the integrator wants it.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **Remaining:** **Resolved.** `./prove dev facts` also elaborates each exercise's protected solution (`solutions/…/exercises/…`) and compares its theorems with the gate and twin (`Prove.chapterFacts`), so a gate law proved in an exercise solution is reported. A lesson's `lean` fence is still covered only through the site's rule that a fence is a verbatim part of a committed file.
