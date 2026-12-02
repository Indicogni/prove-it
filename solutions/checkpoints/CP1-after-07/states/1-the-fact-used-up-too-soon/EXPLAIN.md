<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
<!-- The steps and line numbers below were read with `./prove goals` on attempt/TwoLongerWaits.lean (2026-12-01). Every claim about a context or a goal is a theorem in `../StatesEvidence.lean`, checked with `./prove check solutions/checkpoints/CP1-after-07/states/StatesEvidence.lean`. -->
# States task 1: what the states show

**Where it became unprovable.** `unprovable_at` is line 18, `specialize h t`. Before it, `h` says something about every deadline. `specialize` replaces `h` by its instance at `t` (06-01): afterwards the context knows only that some wait is longer than `t`. Take the schedule that always waits 1 second, `t = 0` and `j = 0`: after the last step, `hj : t < s j` holds, and the goal asks for a retry `k` with `s j < s k`, a wait longer than 1 second, which this schedule never has (`task1_context_holds`, `task1_goal_false`). Since the hypotheses can be true while the goal is false, no tactic can close it. The same schedule does not satisfy the original `h` (no wait beats the deadline 1), which is why the claim itself is still true.

**The two values.** A finished proof uses `h` at `t`, then at `s j`, the wait of the retry the first use produced: the second retry has to beat that wait. So `second_use` is `s j`. It first exists after line 19, `obtain ⟨j, hj⟩ := h`, which names `j`; so `exists_after` is `19`, and the general `h` has to survive until then. Use it without consuming it:

```lean
intro h t
obtain ⟨j, hj⟩ := h t
obtain ⟨k, hk⟩ := h (s j)
exact ⟨j, k, hj, hk⟩
```

`intro h t` was not the mistake: `intro` never turns a provable goal into an unprovable one (the SAFE moves of 05-02). The mistake was committing the general fact to one value before every value it had to serve was known: the order problem of `∀ … ∃ …` (06-05), made inside a proof. `have ht := h t` would have kept `h` (06-01).

**Common wrong answers.** Line 20, `exists j`: choosing the `j` from the box is fine; any later `j` would face the same missing fact. Line 19, `obtain`: opening the box of an `∃` loses nothing (06-03). `t` for `second_use`: that is the first use; a second use at `t` only gives another retry longer than `t`, not one longer than retry `j`.

Lessons: 06-01 (`specialize` and `have` on a `∀` fact), 06-03 (opening an `∃` box), 06-05 (quantifier order), 05-02 (SAFE and CHOICE moves).
