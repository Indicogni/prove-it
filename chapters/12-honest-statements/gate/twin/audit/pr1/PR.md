<!-- UNTRUSTED FIXTURE. A teammate's pull request description for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Multiples of 7 are closed under addition

For the calendar library we need that adding two whole numbers of weeks, counted in days, gives a whole number of weeks. This PR adds `multiple_add` in `Multiples.lean`: if `a` and `b` leave remainder 0 on division by 7, so does `a + b`.

The proof is the textbook one. Rewrite the remainder of the sum as the sum of the remainders, put in the two zeros, done. The rewriting step is the standard fact about remainders of sums, stated as `add_mod_seven` so the main proof reads like paper.

`multiple_add` itself builds with no warning, and its proof is one line. Ready to merge.
