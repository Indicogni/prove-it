<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Takes `Agreement` itself as the invariant: the safety property is what we want, so prove it is kept.

Fails: `inv_step` does not build, and `omega` describes a counterexample to induction in four cases. In `applyCommit` it is a state with a prepared replica and an aborted one; in `refuse`, `applyAbort` and `abortWorking` it is a state with a committed replica next to one that is about to abort. `Agreement` is true in each of those states, no run reaches any of them, and one step leads from each to a disagreement.

lesson: 26-03
