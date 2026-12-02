---
id: 31-01-ex1
tier: warm-up
minutes: 5
lesson: 31-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# One numeral, many values

The file supplies a model, `half_nat`: in ℕ, `7 / 2` is 3, proved with `decide`. Four more statements follow, each about one operation in ℕ or ℤ, on numbers the lesson did not evaluate.

1. Before you open the file, write down what you expect for each left side, using the rules of lesson 31-01: `(-9 / 4 : ℤ)`, `(-9 % 4 : ℤ)`, `(9 / -4 : ℤ)` and `(5 - 12 : ℕ)`. (`%` is the remainder, read "mod". For the integers, use the rule the lesson calls Euclidean division: the remainder is at least 0 and less than the size of the divisor.)
2. Open the file and compare your predictions with the right sides. For each one you got wrong, say which rule you used and which rule Lean uses. Check each quotient and remainder by rebuilding the number: divisor times quotient, plus remainder.
3. Prove each statement in its GAP (`g1` to `g4`), the way the model does.

To see a value, type `#eval (-9 / 4 : ℤ)` on a new line at the end of the file and read the Infoview; compare it with the prediction you wrote, then delete the line before you check.

The file is `math/chapters/31-numbers-and-casts/exercises/01-ex1-one-numeral-many-values/HalfAndGap.lean`.

Done when: `./prove check 31-01-ex1` prints "goal met: pass".
