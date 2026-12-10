<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 42-05-ex2m · Model answer

The two leaves are independent. `two_mul_tri (n : Nat) : 2 * tri n = n * (n + 1)` is Gauss's formula doubled, by induction, with `n * n` treated as one unknown in the step. `three_dvd_mul_succ (n : Nat) (h : n % 3 ≠ 1) : 3 ∣ n * (n + 1)` splits on the remainder: if it is 0, 3 divides `n`, which divides `n * (n + 1)`; if it is 2, 3 divides `n + 1`, which divides `(n + 1) * n`. The main theorem rewrites `n * (n + 1)` as `2 * tri n` in the second leaf and lets `omega` finish: from "3 divides 2 times a number" it concludes "3 divides the number", which is linear arithmetic with a fixed divisor. The hypothesis is needed: for `n = 1`, `tri 1 = 1`.
