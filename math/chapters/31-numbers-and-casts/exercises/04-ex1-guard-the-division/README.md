---
id: 31-04-ex1
tier: warm-up
minutes: 5
lesson: 31-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Guard the division

Three proofs from lesson 31-04 are worked for you at the top of the file: `div_self_guarded` clears a denominator, `mul_self_le_of_le` compares two products, and `nonneg_int_is_nat` moves an integer into the natural numbers. Read them, then adapt each one to a new statement.

1. `div_mul_guarded` (GAP `g1`): divide `a` by a nonzero `b`, multiply by `b`, and you have `a` again. The guard `hb` is already in the context; read the goal after your first line.
2. `sum_of_reciprocals` (GAP `g2`): `1 / a + 1 / b` is `(a + b) / (a * b)` when neither `a` nor `b` is `0`. Clearing the denominators may leave a goal with no division in it; finish that one too.
3. `mul_le_mul_self` (GAP `g3`): if `0 ≤ a ≤ b`, then `a * b ≤ b * b`.
4. `nonneg_int_succ` (GAP `g4`): one more than an integer that is not negative is the cast of a natural number. Replace `n` by a natural number first, then give the witness.

Each GAP must use the tactic its worked model uses, because this item practises them. `aesop`, `exact?`, `apply?` and `hint` are turned off.

The file is `math/chapters/31-numbers-and-casts/exercises/04-ex1-guard-the-division/GuardedDivision.lean`.

Done when: `./prove check 31-04-ex1` prints "goal met: pass".
