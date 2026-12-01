---
id: 06-06-ex2m
tier: core
minutes: 8
lesson: 06-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Nine is not prime

`IsPrime n` is the course's definition: `n` is at least 2, and every divisor of `n` is 1 or `n`. Is every odd number above 1 prime? The claim comes with its negation, and exactly one of the two is true. This is the workflow of lesson 06-06, and of Gate 06.

1. Fill GAP g1 in `nine_not_prime`. `intro h` is supplied, so `h : IsPrime 9` is a pair; its second part is a `∀`. Open the pair, then use the second part at a divisor of 9 that is neither 1 nor 9. `by decide` checks a fact about fixed numbers, such as `3 ∣ 9`.
2. Write the negation of the claim with `¬` moved all the way in, in `chapters/06-quantifiers/NOTES.md` under 06-06 or on paper. Then try small odd numbers: 3, 5, 7, 9.
3. Fill the GAP of the true slot of the pair and leave the other slot exactly as shipped, with its `sorry -- GAP` line. A theorem proved above is a function you may apply.

If you fill both slots, the check names the false one and asks you to restore its GAP marker.

Repo path: `chapters/06-quantifiers/exercises/06-ex2m-nine-is-not-prime/NotAllOddPrime.lean`

Done when: `./prove check 06-06-ex2m` prints "goal met: pass".
