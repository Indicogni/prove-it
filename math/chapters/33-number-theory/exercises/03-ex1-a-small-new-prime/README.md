---
id: 33-03-ex1
tier: warm-up
minutes: 5
lesson: 33-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A small new prime

The file supplies a model, `exists_prime_not_dvd`: some prime does not divide a nonzero number `m`. It is the prime that divides nothing given, from lesson 33-03, line for line. Its prime is the smallest factor above one of `m + 1`. Read it, then fill the GAP.

1. `exists_prime_not_dvd_le` (GAP `g1`) says the same and one thing more: the prime is at most `m + 1`. Copy the model and keep its prime.
2. The anonymous constructor `⟨_, _, _⟩` in the model's `refine` now needs one more part, for `p ≤ m + 1`. Lesson 33-03 shows a `#check` card for the library fact that a number's smallest factor is at most the number. Read its hypothesis before you use it.

`exact?`, `apply?`, `hint` and `aesop` are turned off for this item, so the change is yours to make. The file imports one Mathlib module, and the library's own theorems about infinitely many primes are not in it.

The last theorem in the file is supplied. It applies yours at 30030, the product of the first six primes, to show that the hypothesis can hold; it passes once your proof does.

The file is `math/chapters/33-number-theory/exercises/03-ex1-a-small-new-prime/SmallNewPrime.lean`.

Done when: `./prove check 33-03-ex1` prints "goal met: pass".
