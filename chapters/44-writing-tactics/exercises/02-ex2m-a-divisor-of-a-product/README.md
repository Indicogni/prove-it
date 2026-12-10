---
id: 44-02-ex2m
tier: core
minutes: 8
lesson: 44-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A divisor of a product

Write the term elaborator `dvd_mul% a b`, a proof of `a ∣ a * b` for natural numbers `a` and `b` (`∣` is read "divides", typed `\mid`). The library fact is `Nat.dvd_mul_right a b : a ∣ a * b` (lesson 10-01).

1. In the GAP `s1`, declare `dvd_mul%` with two `term:max` arguments, and elaborate both.
2. Check that each argument has type `Nat`: `isDefEq (← inferType a) nat`, where `nat` is `Expr.const ``Nat []` (lesson 44-01). A numeral such as `3`, elaborated with `elabTerm a none`, gets a type that is still a hole; `isDefEq` fills that hole with `Nat`, because it may fill holes on either side. Elaborating with an expected type, `elabTerm a (some nat)`, settles the type at once instead.
3. If both are natural numbers, build `Nat.dvd_mul_right a b` with `mkAppM`.
4. Otherwise `throwError` a message that names the argument and its type, with `indentExpr`.

The two theorems below the GAP are supplied and use `dvd_mul%`; the starter stops at the first use with "Unknown identifier", because the syntax does not exist until your `elab` declares it.

The hidden checks use `dvd_mul%` on other variables, other numerals and compound arguments such as `a + b`. They cannot test your message, because a refused use does not elaborate; try `dvd_mul% (2 : Int) 3` below the theorems in the editor, read your message, then delete the test.

This is the math variant. The code variant, `44-02-ex2`, practises the same skill on implications; do either.

Repo path: `chapters/44-writing-tactics/exercises/02-ex2m-a-divisor-of-a-product/DvdMulElab.lean`

Done when: `./prove check 44-02-ex2m` prints "goal met: pass".
