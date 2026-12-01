---
id: 09-01-ex2m
tier: core
minutes: 8
lesson: 09-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Numbers past a bound

How many of the numbers `0, 1, …, n` are at least a bound `m`? `atLeastUpTo m n` counts them one number at a time; the claim is that the count is `n + 1 - m`, where `-` stops at `0` (so `2 + 1 - 7 = 0`).

The file holds `evensUpTo_eq`, proved in full: a count of the even numbers and its closed form `n / 2 + 1`. It is your model, but not a template: the two definitions differ in one case.

1. Check the claim by hand at `m = 3` with `n = 1` and `n = 5`.
2. Compare the base cases of `evensUpTo` and `atLeastUpTo`. Which one does Lean compute to a number without knowing `m`?
3. Prove `atLeastUpTo_eq`. Decide, case by case, where the model's proof still fits and where it needs a `split`.

The file is `chapters/09-recursion-and-specs/exercises/01-ex2m-numbers-past-a-bound/AtLeastUpTo.lean`.

Done when: `./prove check 09-01-ex2m` prints "goal met: pass".
