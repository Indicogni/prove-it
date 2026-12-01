---
id: 07-02-ex2m
tier: core
minutes: 8
lesson: 07-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Multiples by rewriting

`a ∣ b` (read "a divides b", typed `\mid`) means `∃ c, b = a * c`: `b` is `a` times something.

1. `dvd_mul_left`: every number divides its multiples, even when the factor is written on the left, as in `b * a`. Name the witness with `exists`; Lean then shows the equation left to prove. Its two sides are products in different orders: one rewrite makes them the same text.
2. `scaled_multiple`: if `a = d * k`, then `c * a = d * (k * c)`. Replace `a` with the hypothesis, then reorder and regroup the product on the left until it reads `d * (k * c)`. Watch the goal after each rule; give `Nat.mul_comm` an argument if it swaps the wrong product.

The check asks for `rw` in both theorems. The file ends with a witness: `scaled_multiple` applied to numbers that satisfy its hypothesis, which `./prove check` proves once your proof is done.

The file is `chapters/07-equality/exercises/02-ex2m-multiples-by-rewriting/MultiplesByRewriting.lean`. A code variant of the same skill is `07-02-ex2`; do either.

Done when: `./prove check 07-02-ex2m` prints "goal met: pass".
