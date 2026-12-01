---
id: 01-05-ex3
tier: stretch
minutes: 20
lesson: 01-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A faster prime test

Chapter 00's `isPrime n` tries every number from 2 to n - 1 as a divisor. For a thirteen-digit number that is far too many tries. `isPrimeFast n` tries the divisors from 2 to `bound n` only, using the supplied `noDivisorUpTo`. You write `bound`: the largest divisor the fast test needs to try. This item is the chapter's Stretch: off the clock, for the mastery path.

1. Think on paper first. If `n` is composite, it is `a * b` with 2 ≤ a ≤ b. How large can the smaller factor `a` be?
2. The file supplies `sqrtFloor n`, the square root of `n` rounded down. In the GAP, replace `sorry` with the body of `bound`, an expression in `n` that uses the supplied functions, and delete the `-- GAP` marker. Leave the lines that start with `-- >>>` and `-- <<<` as they are; only the GAP region is yours.
3. Run the check below. Then try a bound that is one too small, and a bound that is far too large, and read what each check says.

What the hidden checks evaluate: `isPrimeFast n == isPrime n` for every `n` from 0 to 1000, so a bound that is too small fails here; `isPrimeFast 1000000000039 == true`, a thirteen-digit prime; and `isPrimeFast` is `false` on two thirteen-digit composites, `1000003 * 1000003` and `999983 * 1000003`, whose smallest factor sits close to their square root, so a bound that is right only for small `n` fails there. A bound that is far too large gives the right answer, but too slowly: the check stops after its time limit and reports a timeout.

These are tests, not a proof: they settle 1001 inputs and three more. Why your bound is right for every `n` is the argument you wrote in step 1.

Repo path: `chapters/01-values-types-functions/exercises/05-ex3-a-faster-prime-test/FastPrime.lean`

Done when: `./prove check 01-05-ex3` prints "goal met: pass".
