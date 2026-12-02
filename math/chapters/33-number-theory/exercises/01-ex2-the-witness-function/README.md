---
id: 33-01-ex2
tier: core
minutes: 8
lesson: 33-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The witness function

Lesson 33-01 defined the witness function, `quotientIfDivides d n`: it answers `some (n / d)` when `n % d = 0`, and `none` otherwise. The lesson proved one direction, `eq_mul_of_quotientIfDivides`: an answer `some q` gives `n = d * q`. Now prove the other direction from a blank proof.

1. `quotientIfDivides_of_dvd` (GAP `g1`): when `d ∣ n`, the function answers `some (n / d)`. The goal is about a function whose body is an `if`. Open the definition with `unfold`. The checker for this item does not accept `split` yet, although the worked example uses it. Split on the condition with `by_cases hmod : n % d = 0` instead; it reaches the same two goals, one that knows the condition holds and one that knows it fails. In the first, once you rewrite with `hmod`, the `if` picks its first branch and both sides match (lesson 33-01 shows `simp [hmod]` doing this). In the second, the failed condition contradicts `h`.
2. You may state helper lemmas in the `helpers` region, above the theorem.

The statement has no hypothesis `0 < d`. Before you start, decide whether it needs one: what does `0 ∣ n` say about `n`, and what is `0 % 0`? Lesson 33-01 shows both.

The library fact that links a divisibility to a remainder is `Nat.mod_eq_zero_of_dvd`; its card is in lesson 33-01. `exact?`, `apply?`, `hint` and `aesop` are turned off here. The last theorem in the file applies yours to `59 ∣ 30031`; it passes once your proof does.

The file is `math/chapters/33-number-theory/exercises/01-ex2-the-witness-function/WitnessFunction.lean`.

Done when: `./prove check 33-01-ex2` prints "goal met: pass".
