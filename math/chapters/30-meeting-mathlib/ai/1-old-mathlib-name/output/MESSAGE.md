<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Here is `mean_le`, proved in one line in `Proof.lean.txt`.

It combines two standard Mathlib lemmas: `Real.add_pow_two_ge_two_mul` gives `2 * a * b ≤ a ^ 2 + b ^ 2`,
and `div_le_div_of_le` divides both sides of an inequality by a nonnegative number. Since
`0 < c`, `hc.le` supplies `0 ≤ c`. No tactics, no `sorry`, nothing custom: it should drop into
any project that imports Mathlib.
