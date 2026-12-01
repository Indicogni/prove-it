<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Checkpoint 1, proof-state reading: answers

Each claim below is a theorem in `StatesEvidence.lean` in this folder, checked with
`./prove check solutions/checkpoints/CP1-after-07/states/StatesEvidence.lean`.

## Task 1: the fact used up too soon

1. **The step:** `specialize h t`.
2. **Why.** Before it, `h` says something about every deadline. `specialize` replaces `h` by its
   instance at `t` (06-01): afterwards the context knows only that some wait is longer than `t`.
   Take the schedule that always waits 1 second, `t = 0` and `j = 0`: after the last step,
   `hj : t < s j` holds, and the goal asks for a retry `k` with `s j < s k`, a wait longer than
   1 second, which this schedule never has (`task1_context_holds`, `task1_goal_false`). Since
   the hypotheses can be true while the goal is false, no tactic can close it. The same schedule
   does not satisfy the original `h` (no wait beats the deadline 1), which is why the claim
   itself is still true.
3. **The two values.** A finished proof uses `h` at `t`, then at `s j`, the wait of the retry the
   first use produced. `s j` first exists after `obtain ⟨j, hj⟩`, so the general `h` has to
   survive until then. Use it without consuming it:

   ```lean
   intro h t
   obtain ⟨j, hj⟩ := h t
   obtain ⟨k, hk⟩ := h (s j)
   exact ⟨j, k, hj, hk⟩
   ```

   `intro h t` was not the mistake: `intro` never turns a provable goal into an unprovable one
   (the SAFE moves of 05-02). The mistake was committing the general fact to one value before
   every value it had to serve was known: the order problem of `∀ … ∃ …` (06-05), made inside a
   proof. `have ht := h t` would have kept `h` (06-01).

**Common wrong answers.** "`exists j`": choosing the `j` from the box is fine; any later `j`
would face the same missing fact. "`obtain`": opening the box of an `∃` loses nothing (06-03).

## Task 2: the witness that falls short

1. **The step:** `exists n / 4`. `omega` reports the error, but the goal was already false for
   some `n` before `omega` ran: `unfold quota` replaced `quota (n / 4)` by its definition and kept
   the goal exactly as true or as false as it was.
2. **Why.** `/` on `Nat` rounds down. At `n = 2` the witness is window `2 / 4 = 0`, which allows
   `4 * 0 + 1 = 1` request, fewer than 2 (`task2_goal_false_at_two`). The goal holds at `n = 0`
   and `n = 1` (`task2_goal_true_below_two`), so 2 is the smallest counterexample. `omega`'s
   message says the same in its own terms: it names `a` for `n` and `b` for `n / 4`, and its
   last constraint between them says that `n` leaves a remainder of 2 or 3 on division by 4,
   which is exactly where the goal fails.
3. **A witness that works:** `n` itself. Window `n` allows `4 * n + 1` requests, which is at least
   `n` for every `n` (`some_window_allows`). In a `∀ … ∃ …` statement the witness may depend on
   `n` (06-05), but it has to work for every `n`, so check it at small values before you commit.

**Common wrong answers.** "`omega`": it is the step that reports the problem, not the one that
caused it. "`unfold quota`": unfolding a definition changes how the goal is written, never
whether it is true.
