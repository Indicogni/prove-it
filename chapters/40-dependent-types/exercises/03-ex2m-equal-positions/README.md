---
id: 40-03-ex2m
tier: core
minutes: 12
lesson: 40-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Equal positions

A vector `c` of length `n` holds the coefficients of a polynomial, `c₀ + c₁x + … `, the constant term first. A position is a number `i` together with a proof `hi : i < n` that it is in range, so the coefficient at a position is a function of three arguments.

1. In GAP `s1`, write `Vec.coeff c i hi`: the coefficient at position `i`, counting from 0. Keep the header as it is. A `match` on `c`, `i` and `hi` together lets each case say what `n` is.
2. Prove `coeff_example` and `coeff_zero`: the coefficient at position 1 of `3 + 5x + 7x²`, and what position 0 holds. They follow by computation when your definition is right.
3. Write `ShiftsUp co` in region `s2`: the statement that a coefficient reader `co` sees every coefficient move one position up when a new constant term is put in front of a polynomial, as multiplying by `x` and adding a constant does. Then prove `coeff_succ : ShiftsUp Vec.coeff`, and `kills_constTerm`: an earlier attempt, `Vec.constTerm`, which returns the constant term at every position, does not satisfy your statement. Nobody grades your statement by reading it: the grader refutes it on `Vec.constTerm` and applies it at every polynomial and position. Each position comes with its own range proof; why does it not matter which proof?
4. Prove `coeff_congr` and `dvd_coeff_of_eq`: equal positions give equal coefficients, and divisibility passes from one to the other. Which hypothesis mentions `i`, besides the position?
5. Prove `coeff_zero_le_sum`: for a polynomial with `n + m` coefficients, at least one, the constant term is at most the sum of the coefficients (the value at `x = 1`). Here `n + m` appears in the type of `c`, in `h` and in the goal. Make it a variable everywhere it appears at once: as lesson 40-03 shows with `GeneralizeOnePlace`, `generalize` changes only the hypotheses you list after `at`, so list each one that mentions `n + m`.

You may add lemmas of your own in the `helpers` region.

File: `chapters/40-dependent-types/exercises/03-ex2m-equal-positions/CoefficientAt.lean`

Done when: `./prove check 40-03-ex2m` prints "goal met: pass".
