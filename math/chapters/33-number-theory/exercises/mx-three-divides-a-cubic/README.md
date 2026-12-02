---
id: 33-mx
tier: mixed
minutes: 12
lesson: 33-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Three divides a cubic

Compute `n ^ 3 + 2 * n` for `n` from 0 to 4: 0, 3, 12, 33, 72. Each is a multiple of 3. Five values are evidence, not a proof.

1. Prove `three_dvd_cube_add_two_mul`: for every natural number `n`, 3 divides `n ^ 3 + 2 * n`. The statement casts `n` into ℤ and reads the divisibility there, `(3 : ℤ) ∣ (n : ℤ) ^ 3 + 2 * n`, as an algebra fact would be stated.

Decide first where you want to work: in ℤ, or back in ℕ, where chapter 33's tools for remainders apply. Lemmas of your own, if you want any, go in the `helpers` region. In this chapter the checker does not yet accept `^` in lines you type; the statement already contains every power you need. When you need a power fact, let Lean state it: `have hp := Nat.pow_mod …` with no type, then read it in the Infoview.

`exact?`, `apply?`, `hint` and `aesop` are turned off for this item.

The file is `math/chapters/33-number-theory/exercises/mx-three-divides-a-cubic/CubicDivisible.lean`.

Done when: `./prove check 33-mx` prints "goal met: pass".
