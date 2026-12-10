<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
<!-- The steps, line numbers and the `omega` message below were read with `./prove goals` and `./prove check` on attempt/QuotaReaches.lean (2026-12-01). Every claim about a goal is a theorem in `../StatesEvidence.lean`, checked with `./prove check solutions/checkpoints/CP1-after-07/states/StatesEvidence.lean`. -->
# States task 2: what the states show

**Where it became unprovable.** `unprovable_at` is line 18, `exists n / 4`. `omega` reports the error, but the goal was already false for some `n` before `omega` ran: `unfold quota` replaced `quota (n / 4)` by its definition and kept the goal exactly as true or as false as it was.

**Why.** `/` on `Nat` rounds down (01-05, or 01-00 on the fast lane). At `n = 2` the witness is window `2 / 4 = 0`, which allows `4 * 0 + 1 = 1` request, fewer than 2 (`task2_goal_false_at_two`, `task2_window_allows_one`). The goal holds at `n = 0` and `n = 1` (`task2_goal_true_below_two`), so `smallest_n` is `2` and `window_allows` is `1`. `omega`'s message says the same in its own terms: it names `a` for `n` and `b` for `n / 4`, and its last constraint between them says that `n` leaves a remainder of 2 or 3 on division by 4, which is exactly where the goal fails.

**A witness that works:** `n` itself. Window `n` allows `4 * n + 1` requests, which is at least `n` for every `n` (`some_window_allows`):

```lean
exists n
unfold quota
omega
```

In a `∀ … ∃ …` statement the witness may depend on `n` (06-05), but it has to work for every `n`, so check it at small values before you commit (06-04).

**Common wrong answers.** Line 20, `omega`: it is the step that reports the problem, not the one that caused it. Line 19, `unfold quota`: unfolding a definition changes how the goal is written, never whether it is true. `4` or `3` for `smallest_n`: the goal fails at every `n` that leaves remainder 2 or 3, and 2 is the first of them.

Lessons: 06-04 (building witnesses), 06-05 (a witness may depend on the variable, but must work for every value), 01-05 (what a definition computes, `/` on `Nat`; 01-00 on the fast lane), 07-05 (reading `omega`'s counterexample).
