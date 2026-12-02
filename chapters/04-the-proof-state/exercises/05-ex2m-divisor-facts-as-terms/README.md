---
id: 04-05-ex2m
tier: core
minutes: 8
lesson: 04-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Divisor facts as terms

Three proofs about divisibility on `Nat`, each written as a term with no `by`. The library facts are `Nat.dvd_trans` (lesson 03-04), `Nat.le_of_dvd` (04-01), `Nat.dvd_add` and `Nat.dvd_antisymm` (04-03); their `#check` cards are in `chapters/04-the-proof-state/demos/LibraryCards.lean` (`∣` is read "divides" and typed `\mid`).

1. `le_sum_three`: a common divisor `d` of `a`, `b` and `c` is at most `a + b + c`, when that sum is positive. Prove it in one nested term: `Nat.le_of_dvd` applied to a proof that itself applies `Nat.dvd_add`, twice. `a + b + c` is read `(a + b) + c`.
2. `le_both_ways`: two positive numbers that divide each other are each at most the other. Prove the pair `a ≤ b ∧ b ≤ a` with the angle brackets `⟨ , ⟩` (typed `\<` and `\>`), one term per half.
3. `cycle_ends`: three numbers that divide each other in a cycle; the goal is `a = c`. The term names `hac : a ∣ c` with `have`, and its proof is the GAP; after it, `show a = c from` restates the goal and the last step is supplied. Write the term of type `a ∣ c`.

The grader checks what each proof proves, not its mode: a `by` block passes too, so "with no `by`" is a self-check until the engine can grade it. `trivial` is turned off for this item. Each theorem has a witness at the end of the file: the theorem applied to concrete numbers, with `decide` checking each hypothesis.

This is the math variant. The code variant, 04-05-ex2, practises the same skill on the share service; do either.

Repo path: `chapters/04-the-proof-state/exercises/05-ex2m-divisor-facts-as-terms/DivisorTerms.lean`

Done when: `./prove check 04-05-ex2m` prints "goal met: pass".
