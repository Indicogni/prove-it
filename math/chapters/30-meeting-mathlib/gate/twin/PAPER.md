<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 30 twin paper item: powers of a number above 1 grow

This part is graded by you, against "30-gate-twin paper rubric" in
`math/chapters/30-meeting-mathlib/HINTS.md`. Write your answers in your own `NOTES.md`
(`./prove notes 30`) or on paper, then open the rubric.

## 1. The claim, in prose

For a real number `a` and natural numbers `m` and `n`:

> if 1 < a and m < n, then aᵐ < aⁿ.

Prove it in plain mathematical prose, without Lean. You may use the rules you already trust for
real numbers: multiplying both sides of `x < y` by a number `c > 0` keeps `cx < cy`; a product of
positive numbers is positive; and a product of numbers above 1 is above 1. A hint for the shape:
since `m < n`, you can write `n = m + k` for some natural number `k`. What do you know about `k`?

## 2. Which hypothesis, where

Mark every step that uses `1 < a`, and every step that uses `m < n`. The hypothesis `1 < a` is
used twice, in two different ways: say what each use gives you.

Then test each hypothesis by an example. Find an `a` with `0 < a < 1` and `m < n` for which
`aᵐ < aⁿ` fails. Find what happens at `a = 1`. Find what happens when `m = n`.

## 3. The general statement Mathlib proves

In two or three sentences: name the Mathlib lemma your answer to `power_grows` used, and state in
words what it proves and over which kinds of numbers. Its `#check` card shows two kinds of
argument: the hypotheses you pass, and the exponents `m` and `n`, which you never wrote. How did
Lean know which `m` and `n` you meant?
