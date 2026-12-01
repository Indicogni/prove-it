<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
<!-- The goals quoted below were read with `./prove goals` on attempt/ThreeAttempt.lean (2026-12-01). They become generated facts once `dev facts` covers checkpoint attempts (DECISIONS/open-CP2-requests.md §5). -->
# States task 2: what the states show

**Where it became unprovable.** After `obtain ⟨k, hk⟩ := ih`, the state has `hk : m = 3 * k ∨ m = 3 * k + 1 ∨ m = 3 * k + 2` and the goal `∃ k, m + 1 = 3 * k ∨ …`, where this `k` is a new bound name, not the `k` of `hk`. That goal is true in all three cases. Then `exists k` picks the witness `k` for `m + 1`, and the goal becomes `m + 1 = 3 * k ∨ m + 1 = 3 * k + 1 ∨ m + 1 = 3 * k + 2`. In the third case of `hk`, `m = 3 * k + 2`, so `m + 1 = 3 * k + 3`, which matches none of the three equations. The hypotheses allow that case, so from this line on the goal cannot be proved. `unprovable_at` is line 18, `exists k`; `bad_remainder` is `2`.

**`omega` only reported it.** `omega` adds the opposite of the goal to the facts it reads and looks for values that satisfy them all. In the third case of `hk` it finds some, so it fails. It is not too weak for this goal: no tactic could prove it. The tactic that fails is often not the step that went wrong, which is why you read the states before the error.

**The fix.** `exists k` is a CHOICE (lesson 05-02, 06-04): it commits to a witness, and a wrong commitment cannot be undone by later steps. Make the case split first, `rcases hk with h | h | h`, then choose per case: `k` when `m = 3 * k` (the number `m + 1` is `3 * k + 1`), `k` when `m = 3 * k + 1`, and `k + 1` when `m = 3 * k + 2`, since `3 * k + 3 = 3 * (k + 1)`. So the witness is `k + 1`, and the answer to `witness` is `1`. Each case then closes by `omega`. A one-line witness such as `n / 3` would skip the choice altogether, which is why the task refuses `/` and `%` in the proof.

Lessons: 05-02 and 06-04 (CHOICE moves and witnesses), 08-01 (induction), 11-02 (find the counterexample first: the case `m = 3 * k + 2`).
