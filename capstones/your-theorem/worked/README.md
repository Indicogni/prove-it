<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Worked examples

Two complete your-theorem capstones, one per branch, each from milestone 1 to the export, written the way a learner would write them:

- `software.md`: a bill split among friends. A function from an app, a sum that must not lose a cent, a fairness property, an invariant inside and beside a type, and the contract of the ledger that records payments. Its Lean files are in `software/`.
- `math.md`: the inequality of arithmetic and geometric means for two numbers. A result from a course, tested in core Lean, then stated over the reals with Mathlib, with its guards, its casts and a blueprint. Its core file is in `math/`; its Mathlib files are in `math/capstones/your-theorem/worked/`, because files under `math/` are the ones checked with Mathlib.

**Read both, whichever branch you took.** Your claim is not either of these, so reading them is not a hint: it shows what a finished capstone looks like. How the milestones feed the deliverables, what a kill is for, how a plan changes when a node turns out false, what goes into "Not proved", and how a learner scores their own work. The software example shows `./prove mutate` and `./prove ai-check` at work; the mathematics example shows junk values, casts and a guard that hid in a type.

Each worked example ends with the learner's own score against `RUBRIC.md`, with the reasons. Neither is a perfect 21: a score with its gaps named is more useful to you than a perfect one.

**The files are checked.** Every Lean block in the two documents is copied from a file in these folders. Each file has its own namespace (`Split`, `SplitPlan`, `AmGmLeaves`, …), as `BRIEF.md` asks, so that copied into one folder they export and build side by side. `./prove check --all` checks each file against its `.check.toml`: the finished files pass, and the blueprint stages, the contract and the core file of milestone 5 are `sorry` on purpose. You can run every command the documents quote on these files yourself, from the repository root.

| File | What it is |
|---|---|
| `software/Split.lean` | the software claim, finished: tests, statements, proofs, witnesses, kills, the invariant, the decidable statement for `./prove mutate` |
| `software/stages/FirstPlan.lean`, `software/stages/Plan.lean`, `software/stages/Leaves.lean` | its blueprint: stage 1 as first written, stage 1 as restated, stage 2 |
| `software/stages/Attempts.lean` | the two proof attempts whose goals `software.md` shows (`./prove goals` on its `@m4` and `@zero` anchors) |
| `software/CONTRACT.lean` | the contract of the settlement ledger (milestone 7, D3) |
| `software/CONTRACT_KILLS.lean` | three wrong implementations the contract rejects |
| `software/Settle.lean` | one implementation the contract accepts |
| `math/AmGmCore.lean` | the mathematics claim at milestone 5, in core Lean, its main proof still `sorry` |
| `math/capstones/your-theorem/worked/AmGm.lean` | the mathematics claim, finished, with Mathlib |
| `math/capstones/your-theorem/worked/stages/FirstPlan.lean`, `…/Plan.lean`, `…/Leaves.lean` | its blueprint: stage 1 as first written, stage 1 as restated, stage 2 |
