---
id: 31-02-st
tier: read-state
minutes: 8
lesson: 31-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The cast that stayed

Two demos of lesson 31-02 run a cast tactic on a goal about the range length `hi - lo` of natural numbers, once without a fact about `lo` and `hi` and once with it. `math/chapters/31-numbers-and-casts/demos/ZifyNeedsTheFact.lean` runs `zify` on `hi - lo + lo = hi` (the theorem `gap_add`), and `demos/CastSubNeedsLe.lean` runs `push_cast` on `((hi - lo : ℕ) : ℤ) = (hi : ℤ) - lo`. In both, the first theorem is left with an unsolved goal. Print the reports:

```sh
./prove check math/chapters/31-numbers-and-casts/demos/ZifyNeedsTheFact.lean
./prove check math/chapters/31-numbers-and-casts/demos/CastSubNeedsLe.lean
```

Read each goal as lesson 31-02 reads them, then write four answers in `ANSWERS.toml`. Copy symbols from the reports where you can; `<=` is accepted for `≤`.

1. `stuck_cast`: in both goals, one subterm still sits under a single cast. Copy it, with its arrow.
2. `missing_fact`: which fact about `lo` and `hi` would let the cast split? Write it as a comparison.
3. `true_without_fact`: is the claim of `gap_add`, `hi - lo + lo = hi`, true for every pair of natural numbers `lo` and `hi`? Write `yes` or `no`, in lower case.
4. `why`: why did `zify` leave the goal in that state? Write one letter from the list below.

The reasons for question 4:

- A: the cast of a difference is the difference of the casts only when `lo ≤ hi`, and `zify` was not told that.
- B: `zify` turned every subtraction into a subtraction of integers, so the goal is now about `↑hi - ↑lo`; it is open only because `omega` has not run yet.
- C: the cast of a difference is always the difference of the casts, so the goal was true as stated, and `zify` stopped before closing it.

Repo path: `math/chapters/31-numbers-and-casts/exercises/02-st-the-cast-that-stayed/ANSWERS.toml`

Done when: `./prove check 31-02-st` prints "goal met: every answer matches the protected answers".
