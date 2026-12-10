---
id: 42-05-ex2m
tier: core
minutes: 8
lesson: 42-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Blueprint a bound

The file defines the triangular numbers, `tri n = 0 + 1 + ⋯ + n`. The main theorem is locked (`∣` is read "divides"; `%` is the remainder):

```lean
theorem three_dvd_tri (n : Nat) (h : n % 3 ≠ 1) : 3 ∣ tri n := by
```

In words: if `n` does not leave remainder 1 on division by 3, then 3 divides the `n`-th triangular number. (The converse also holds, but the theorem does not state it and you are not asked for it. Check `n = 1`: `tri 1 = 1`.) `omega` understands divisibility by a numeral: it reads `3 ∣ x` as "`x` leaves remainder 0 on division by 3". Here is its blueprint on paper:

| Node | Claim in words | Uses |
|---|---|---|
| `two_mul_tri` | Gauss's formula, doubled so that no division appears: twice `tri n` is `n` times `n + 1` | nothing (a leaf) |
| `three_dvd_mul_succ` | if `n % 3 ≠ 1`, then 3 divides `n` times `n + 1` | nothing (a leaf) |
| `three_dvd_tri` | the main theorem: 3 divides twice `tri n`, and 3 and 2 share no factor | both leaves |

1. In the `helpers` region, state both leaves in Lean, each with `sorry` as its proof. Run `./prove deps chapters/42-proof-engineering/exercises/05-ex2m-blueprint-a-bound/BlueprintABound.lean`.
2. Prove the main theorem from the two leaves (GAP `g1`); `./prove deps` now shows it blocked. If the proof does not go through, fix a leaf's statement, not the main theorem.
3. Prove each leaf. For the second, the case where `n` is a multiple of 3 and the case where `n + 1` is are different proofs.

The main theorem's proof must cite both leaves by these names. State each leaf with its arguments as in the table, `(n : Nat)` and `(n : Nat) (h : n % 3 ≠ 1)`: the check derives each claim of the table from your statement, so a leaf that says something else does not pass. The witness at the end of the file applies it to `n = 5`.

File: `chapters/42-proof-engineering/exercises/05-ex2m-blueprint-a-bound/BlueprintABound.lean`

Done when: `./prove check 42-05-ex2m` prints "goal met: pass".
