<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 46 twin paper item: Gauss's formula without division

This part is graded by you, against "46-gate-twin paper rubric" in
`math/chapters/46-mathlib-in-depth/HINTS.md`. Write your answers in your own `NOTES.md` or on
paper, then open the rubric.

## 1. The proof in prose

The claim: for every natural number `n`, `2 · T(n) = n(n + 1)`, where `T(n) = 0 + 1 + ⋯ + n`. In
the twin it is `two_mul_triangle`.

Write a proof by induction on `n` in four to six sentences, for a reader who knows what a sum is
and nothing about Lean. Your proof must:

- state the base case and check it;
- state the induction hypothesis and the goal of the step, each as an equation;
- say which fact about `T` turns `T(n + 1)` into something the hypothesis can use, and finish the
  step with one line of algebra a reader can check.

## 2. Why the statement multiplies by 2

The familiar form is `T(n) = n(n + 1) / 2`. In one or two sentences: on the natural numbers, Lean's
`/` rounds down. Why does the file state the formula as `2 * triangle n = n * (n + 1)` instead, and
what extra fact would the divided form need before it says the same thing?

## 3. The old name

In two sentences, for the teammate who named the definition `gaussSum`: why does the twin keep
that name as a deprecated alias instead of deleting it, and why will Mathlib not keep such an alias
forever?
