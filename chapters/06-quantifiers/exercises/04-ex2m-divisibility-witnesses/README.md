---
id: 06-04-ex2m
tier: core
minutes: 8
lesson: 06-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Divisibility witnesses

On `Nat`, `a ∣ b` means "there is a `c` with `b = a * c`": a proof of it is a witness `c` and a proof of that equation.

1. `dvd_of_eq_mul`: you are given `h : b = a * k`. Prove `a ∣ b`. Look at the shape of `h` before you look for a number.
2. `common_multiple_4_6`: find a common multiple of 4 and 6 that is above 0 and below 24, and prove all four conditions.
3. Before you check, answer in `NOTES.md`: why does the statement rule out 0 and 24? Which witness would prove it without the condition `0 < c`, and what would the theorem then tell you about common multiples? The conditions are part of the statement, and the statement is yours to get right.

The witness `dvd_of_eq_mul_witness` is supplied: it applies `dvd_of_eq_mul` at `a := 5`, `b := 35`, `k := 7`, so the check shows that its hypothesis can hold.

The file is `chapters/06-quantifiers/exercises/04-ex2m-divisibility-witnesses/DivisibilityWitnesses.lean`. The code variant of this item is `06-04-ex2`; do either.

Done when: `./prove check 06-04-ex2m` prints "goal met: pass".
