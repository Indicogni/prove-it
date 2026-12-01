<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
<!-- The goals quoted below were read with `./prove goals` on attempt/CountAttempt.lean (2026-12-01). They become generated facts once `dev facts` covers checkpoint attempts (DECISIONS/open-CP2-requests.md §5). -->
# States task 1: what the states show

**Where it was lost.** `n` is a parameter of the theorem, written before the colon, so it is already a fixed variable in the context when the proof starts. `induction xs with` then builds an induction hypothesis about that one `n`: in the `cons` case, `ih : countGo n rest = n + countAbove rest`. Nothing in the proof can change which `n` it talks about afterwards. So the answer to `lost_at` is line 25, `induction xs with`.

**Where it shows.** After `unfold countGo countAbove`, `by_cases hx : 100 < x` and `simp [hx]`, the two branches differ:

- reading not above 100: the walk keeps the count, the goal is `countGo n rest = n + countAbove rest`, and `ih` is exactly that. This branch closes, which is why the teammate thought the plan was nearly right;
- reading above 100: the walk moves on with the count `n + 1`, and the goal is `countGo (n + 1) rest = n + (countAbove rest + 1)`. `ih` is about `countGo n rest`, a different call. No rewrite with `ih` applies, and no amount of unfolding helps, because `rest` is a variable.

So `stuck_branch` is `above`, and `ih` must hold for every starting count: `generalize` is `n`.

**The claim is true.** A stuck step says the proof carries too little (reason (c) of lesson 11-01), not that the claim is false. The fix is to induct with the count taken along, `induction xs generalizing n with`. Then `ih : ∀ n, countGo n rest = n + countAbove rest`, and in the branch above 100 you use it at `n + 1`: `rw [ih (n + 1)]` leaves `n + 1 + countAbove rest = n + (countAbove rest + 1)`, which `omega` closes. The other branch uses `ih n`.

Writing the theorem with `n` after the colon, `∀ n, countGo n xs = …`, and inducting before `intro n` gives the same strong hypothesis. Lessons: 08-04 (when the hypothesis is too weak), 11-01 (reason (c)), 11-05 (strengthen the statement).
