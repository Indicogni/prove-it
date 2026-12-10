---
id: 40-05-ex2m
tier: core
minutes: 16
lesson: 40-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Coefficients inside or beside

A polynomial `a₀ + a₁·x + … + aₙ₋₁·xⁿ⁻¹` with natural-number coefficients is stored as its coefficients, `a₀` first. Its value at `x = 1` is the sum of the coefficients, `Vec.sum` or `sumL` in the file. Multiplying the polynomial by a number `c` multiplies every coefficient by `c`. You write that operation twice, once in each design, and prove the same facts about both.

1. In GAP `s1`, write `Vec.scale c xs`: every coefficient of the vector multiplied by `c`. Its type, fixed in the file, already says that the number of coefficients does not change.
2. In GAP `s2`, write `scaleL c xs`, the same on a plain list.
3. Prove the three closed examples: `1 + 2·x` multiplied by 3 in each design, and `4 + 5·x` multiplied by 0.
4. Prove `sum_scale`: in the vector design, the value at 1 is multiplied by `c`. For the list design, write `ScalesSum sc` in region `s4` yourself: the statement that a scaling `sc` on lists multiplies the value at 1 by the same factor, for every factor and every list. Then prove `sumL_scaleL : ScalesSum scaleL`, and `kills_scaleHead`: an earlier attempt, `scaleHead`, which multiplies only the first coefficient, does not satisfy your statement. Nobody grades your statement by reading it: the grader refutes it on `scaleHead` and applies it at every factor and list. Compare the proofs of `sum_scale` and `sumL_scaleL` when you are done: where do they differ?
5. Prove `length_scaleL`, the theorem only the list design owes, and `dvd_sum_scale`: after multiplying by `c`, the value at 1 is a multiple of `c`. `∣` is read "divides", typed `\mid`.
6. In GAP `s3`, write `truncL k xs` on plain lists: keep only the first `k` coefficients, the polynomial truncated below degree `k`. Prove the closed examples `scaleL_three`, `truncL_example` and `truncL_short`, and `length_truncL`: what is left has `min k` of the old length, `min k n` read "the smaller of `k` and `n`".
7. Then answer, in `NOTES.md` under 40-05, for the optional fourth prompt: in the vector design `scale` has the type `Nat → Vec Nat n → Vec Nat n`, and its length computes along its recursion. What would `trunc` need, with the type `(k : Nat) → Vec Nat n → Vec Nat (min k n)`: would the length each case builds compute to `min k n`, or would it need a theorem and a cast? Which design would you ship for a polynomial library that scales and truncates, and why?

File: `chapters/40-dependent-types/exercises/05-ex2m-coefficients-inside-or-beside/ScaleTwoWays.lean`

Done when: `./prove check 40-05-ex2m` prints "goal met: pass".
