---
id: 01-03-ex2m
tier: core
minutes: 8
lesson: 01-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gauss's closed form

The supplied function `sumTo n` adds 0 + 1 + … + n one number at a time. The story goes that the young Gauss found a shortcut: pair the first number with the last, the second with the one before last, and so on. Every pair has the same sum, and the result is n(n + 1)/2, the `n`-th triangular number. Write that shortcut as the function `triangle`.

1. Read `sumTo`, at the end of the file: one line for 0, and one line for each number after it, which uses the line before. Chapter 02 teaches this way of writing a definition; here you only read it. It comes after `triangle`, so `triangle` cannot call it: the point is the shortcut.
2. The file supplies two helpers: `mul a b` is `a * b` (a times b), and `next n` is `n + 1`. In GAP g1, write the body of `triangle n` as one expression in `n`, built from `mul`, `next` and `/` (divided by, rounding down on `Nat`). Delete the `-- GAP` marker. Only the GAP region is yours.
3. Watch where the division goes. `Nat` division rounds down, so the order of `mul` and `/` changes the value at some inputs; the hints name the trap.
4. Try it in the browser version (the live link in the lesson's PRACTICE section) with lines such as `#eval triangle 4` and `#eval sumTo 4` before `end TriangleForm`.

What the hidden checks evaluate: `triangle 4` against 10, and `triangle n` against `sumTo n` at every `n` from 0 to 100. Agreement at 101 inputs is a test, not a proof: it says nothing about n = 101. Lesson 01-05 turns one such test into a theorem, and chapter 08 proves the formula for every `n`.

Repo path: `chapters/01-values-types-functions/exercises/03-ex2m-gauss-closed-form/TriangleForm.lean`

Done when: `./prove check 01-03-ex2m` prints "goal met: pass".
