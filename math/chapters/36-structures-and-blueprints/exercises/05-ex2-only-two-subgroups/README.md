---
id: 36-05-ex2
tier: core
minutes: 10
lesson: 36-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Only two subgroups

The paper result: a group `G` whose size is a prime `p` has only two subgroups, the trivial subgroup `⊥` (read "bottom", only the identity) and the whole group `⊤` (read "top"). The paper proof, in three sentences:

1. Let `H` be a subgroup. By Lagrange's theorem, the size of `H` divides `p`.
2. A prime has only two divisors, 1 and `p`, so `H` has size 1 or size `p`.
3. A subgroup of size 1 is `⊥`; a subgroup of a finite group with the size of the whole group is `⊤`.

The main statement, `eq_bot_or_eq_top`, is locked. Its blueprint has one node in the middle, sentence 2, and you write it.

1. In the `helpers` region, state and prove a theorem named exactly `card_one_or_p`: for a group `G` of size `p`, with `p` prime, and a subgroup `H` of `G`, the size of `H` is 1 or `p`. Take the same hypotheses as the main statement, in the same form and order (`hp`, then `h`, then `H`). Write the size of `H` as `Nat.card H`. A hidden check applies your lemma to a group of its own with those hypotheses, so a statement that claims something else, such as the conclusion of the main statement, does not pass. Two library facts do the work: Lagrange's theorem from lesson 36-04 and the fact about the divisors of a prime from lesson 33-03.
2. In GAP `g1`, prove `eq_bot_or_eq_top` by citing `card_one_or_p`, then turning each size into a subgroup. Lesson 36-05's `#check` cards name the two facts for that step. The second one needs Lean to know that `G` is finite: `Nat.finite_of_card_ne_zero` gives that from the size, which is not zero, since a prime is not zero.
3. Run the check. Then try once to finish in one line with Mathlib's own theorem, `Subgroup.eq_bot_or_eq_top_of_prime_card`, and read the error. Put your proof back afterwards.

You never need to type `⊥` or `⊤` in this exercise, though you may. The witness at the end of the file applies the theorem to the remainders modulo 3 written as a group with `*`, a group of prime size. It is written for you.

The file is `math/chapters/36-structures-and-blueprints/exercises/05-ex2-only-two-subgroups/OnlyTwoSubgroups.lean`.

Done when: `./prove check 36-05-ex2` prints "goal met: pass".
