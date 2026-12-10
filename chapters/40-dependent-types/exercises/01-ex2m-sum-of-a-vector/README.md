---
id: 40-01-ex2m
tier: core
minutes: 10
lesson: 40-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The sum of a vector

A vector of `n` natural numbers is a point with `n` coordinates, or the list of coefficients of a polynomial. You write the sum of its entries from this description, and prove what it does. The file supplies the lesson's `append`, with the length `m + n`, and `Vec.replicate n a`, the vector of length `n` whose entries are all `a`.

1. Write the body of `Vec.sum`. Its type is fixed, `Vec Nat n → Nat`; the empty vector sums to 0.
2. Prove `kills_three` and `kills_empty`: the sums of the vector 3, 1, 4 and of the empty vector. If your definition is right, both sides compute to the same number. (A theorem named `kills_…` pins your definition: a wrong `sum` makes it false, so the grader can refuse it.)
3. Write `AddsOverJoins s` in region `s2`: the statement that a function `s` from vectors of numbers to numbers adds up over a join, for every two vectors: its value on the joined vector is its value on the first plus its value on the second. Then prove `sum_append : AddsOverJoins Vec.sum`, and `kills_largest`: an earlier attempt, `Vec.largest`, which returns the largest entry, does not satisfy your statement. Nobody grades your statement by reading it: the grader refutes it on `Vec.largest` and applies it at every pair of vectors.
4. Prove `sum_replicate`: `n` entries equal to `a` sum to `n * a`. Before each step, ask which side of each product computes: like `+`, multiplication on `Nat` takes its second number apart, so `0 * a` does not compute.

The grader also checks that your definition uses only the vector's own constructors and `sum` itself.

File: `chapters/40-dependent-types/exercises/01-ex2m-sum-of-a-vector/SumOfAVector.lean`

Done when: `./prove check 40-01-ex2m` prints "goal met: pass".
