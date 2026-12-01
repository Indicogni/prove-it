<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 11-04-ex2m · Model answer

`six_dvd_sq_sum` says that 6 divides `n * (n + 1) * (2 * n + 1)` for every `n`, so the formula for `1 * 1 + 2 * 2 + … + n * n` gives a whole number. The plan: 2 divides the product, 3 divides it, and 2 and 3 together give 6 (`omega`, since divisibility by fixed numbers is linear arithmetic). The factor 2 comes from whichever of `n` and `n + 1` is even. For the factor 3, split on which of `n`, `n + 1`, `n + 2` is a multiple of 3; in the third case `n + 2` is not a factor, but `3 ∣ n + 2` gives `3 ∣ 2 * n + 1` (because `2 * n + 1 = 2 * (n + 2) - 3`), and `omega` proves that step. The file does not prove the sum formula itself: that is a separate theorem by induction.
