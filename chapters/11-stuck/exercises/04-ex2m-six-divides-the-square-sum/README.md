---
id: 11-04-ex2m
tier: core
minutes: 9
lesson: 11-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Six divides the square sum

The sum of the first `n` squares, `1 * 1 + 2 * 2 + … + n * n`, is `n * (n + 1) * (2 * n + 1)` divided by 6. For that to be a whole number, 6 must divide the product. `SixDividesSquares.lean` holds the plan, and it checks: three lemmas whose proofs are `sorry`, and the main theorem `six_dvd_sq_sum` assembled from them. Use "six divides three in a row" in lesson 11-04 (`examples/SixDvd.lean`) as the model.

1. Run `./prove check 11-04-ex2m` and note which declarations depend on `sorry`.
2. Prove `six_dvd_of_two_three`: 2 and 3 divide `m`, so 6 does.
3. Prove `two_dvd_sq_sum`: one of `n` and `n + 1` is even, and the product contains both.
4. Prove `three_dvd_sq_sum`. Split on which of `n`, `n + 1`, `n + 2` is a multiple of 3. Two cases go as in `three_dvd_prod`. In the third, `n + 2` is not a factor of this product: what does `3 ∣ n + 2` tell you about `2 * n + 1`?

After each lemma, run the check and watch the list of declarations that depend on `sorry` shrink.

Repo path: `chapters/11-stuck/exercises/04-ex2m-six-divides-the-square-sum/SixDividesSquares.lean`

Done when: `./prove check 11-04-ex2m` prints "goal met: pass".
