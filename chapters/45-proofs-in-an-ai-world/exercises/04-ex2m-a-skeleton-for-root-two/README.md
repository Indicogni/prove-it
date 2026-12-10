---
id: 45-04-ex2m
tier: core
minutes: 8
lesson: 45-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A skeleton for the square root of 2

The classical proof that the square root of 2 is not a fraction, as a skeleton over the natural numbers. Suppose `a / b` is a fraction in lowest terms whose square is 2, so `a ^ 2 = 2 * b ^ 2` (`^` is read "to the power").

- **Sentence 1.** `a ^ 2` is even, so `a` is even.
- **Sentence 2.** Write `a = 2 * c`. Then `4 * c ^ 2 = 2 * b ^ 2`, so `b ^ 2 = 2 * c ^ 2` is even, and `b` is even (this uses sentence 1).
- **Sentence 3.** But `a` and `b` are in lowest terms, so they are not both even.

"Lowest terms" is the file's definition `Coprime a b`: every number that divides both `a` and `b` is 1 (`∣` is read "divides", typed `\mid`). The main theorem, `no_root_two`, is stated and already proved from the three sentences, so the plan is checked. The three sentences are the leaves, and their proofs are yours.

1. `two_dvd_of_two_dvd_sq` (GAP `g1`): `a` leaves remainder 0 or 1 after division by 2, and `omega` can say which; in the odd case, write `a` as `2 * m + 1`, and a square of that is odd.
2. `two_dvd_right` (GAP `g2`): the check requires that your proof cite `two_dvd_of_two_dvd_sq` by name. That citation is an edge of the blueprint.
3. `not_both_even` (GAP `g3`): unfold what `Coprime` gives you for the divisor 2.
4. Write each proof in place of its `sorry -- GAP` line (keep the `>>>` and `<<<` lines) and run the check.

Your proofs may write `^`, as the statements do, and `subst`.

The two witnesses at the end of the file apply sentences 1 and 2 to numbers where their hypotheses hold; they are written for you. Sentence 3 and the main theorem have no witness: their hypotheses are meant never to hold together.

The file is `chapters/45-proofs-in-an-ai-world/exercises/04-ex2m-a-skeleton-for-root-two/RootTwoSkeleton.lean`.

Done when: `./prove check 45-04-ex2m` prints "goal met: pass".
