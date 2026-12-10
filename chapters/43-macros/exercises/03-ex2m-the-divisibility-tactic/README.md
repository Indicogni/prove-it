---
id: 43-03-ex2m
tier: core
minutes: 8
lesson: 43-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The divisibility tactic

Write a tactic `dvd_close` that proves `d ∣ e` on `Nat` (read "d divides e", typed `\mid`) when `e` is a sum, and `d` divides each summand for a reason you can see: the summand is a numeral `d` divides, `d` itself, `d` times something, something times `d`, or a numeral multiple of `d` times something (3 divides `6 * a`, because 3 divides 6).

1. In the GAP `s1`, declare `dvd_close` with `syntax` (category `tactic`, no arguments), then give it one `macro_rules` rule per kind of summand, and one rule that splits a sum and calls `dvd_close` on each half.
2. Prove each of `three_dvd`, `seven_dvd` and `three_dvd_six_mul` with the single line `dvd_close`.
3. Run the check. The course's hidden checks use `dvd_close` on sums the file does not state, some with more summands.

Lesson 43-03's version of the tactic has no rule for a numeral multiple of `d` times something; `three_dvd_six_mul` needs one. Lean falls back to an older rule only when the newer rule's expansion throws an error as a tactic. `omega`, `grind`, `simp`, `simp_all`, `simp_arith` and `norm_num` are refused in this item, inside your rules too: each can turn divisibility by a numeral into arithmetic on its own, so one rule naming any of them would close every goal here without the rules this item is about.

A macro you write runs while Lean reads the file, during your check too.

File: `chapters/43-macros/exercises/03-ex2m-the-divisibility-tactic/DvdClose.lean`

Done when: `./prove check 43-03-ex2m` prints "goal met: pass".
