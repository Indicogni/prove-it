---
id: 01-02-ex2
tier: core
minutes: 8
lesson: 01-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The algebra that `Nat` breaks

School algebra lets you move terms around: 3 − 8 + 10 and 3 + 10 − 8 are the same number. On `Nat`, where subtraction stops at zero, that move can change the value. You predict one pair of values, find where one law of algebra first breaks, and then find a request that lesson 01-02's quota check lets through although the customer cannot pay for it. You write five numbers and no proof.

1. **g1, g2.** The values of `(3 : Nat) - 8 + 10` and `(3 : Nat) + 10 - 8`. Work each one left to right, one operation at a time, and ask at each step whether the number goes below zero.
2. **g3.** In ℤ, a − b + b = a for every a and b. On `Nat`, take a = 5. `firstBreak` is the smallest natural number b for which `(5 : Nat) - b + b` is not 5. Try b = 0, 1, 2, … on paper.
3. **g4, g5.** The quota check of lesson 01-02 serves a request when `remaining - cost ≥ 0`. Find a customer who still has some tokens, `quotaRemaining` (at least 1), and a request `quotaCost` that costs more than that, for which the check on `Nat` still answers `true`.
4. In each GAP, replace `sorry` with your number and delete the `-- GAP` marker at the end of that line. Leave the lines that start with `-- >>>` and `-- <<<` as they are. Only the GAP regions are yours.
5. Write the number itself; the check refuses a copy of the expression, because the point is that you work out the value. Every answer is 0 or more.
6. Run the check below.

What the hidden checks evaluate: your two values against the values Lean computes for their expressions; `(5 : Nat) - b + b` is not 5 at your `firstBreak` and is 5 at every smaller b; and for your request, `quotaRemaining` is not 0, `quotaCost` is larger, and `quotaRemaining - quotaCost ≥ 0` is still `true`.

When you are done, write in your notes (`./prove notes 01`) for which a and b the law a − b + b = a holds on `Nat`, and for which requests the quota check says yes.

Repo path: `chapters/01-values-types-functions/exercises/02-ex2-algebra-that-nat-breaks/NatAlgebra.lean`

Done when: `./prove check 01-02-ex2` prints "goal met: pass".
