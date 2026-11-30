---
id: 04-05-ex2m
tier: core
minutes: 8
lesson: 04-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The chain as a term

Three proofs about divisibility on `Nat`, each written as a term with no `by`. The library facts are `Nat.dvd_refl a : a ∣ a` and `Nat.dvd_trans`, which turns `a ∣ b` and `b ∣ c` into `a ∣ c` (lesson 03-04; `∣` is read "divides" and typed `\mid`).

1. `dvd_five`: from the four links `hab`, `hbc`, `hcd` and `hde`, prove `a ∣ e` in one nested term: `Nat.dvd_trans` applied to proofs that themselves apply `Nat.dvd_trans`.
2. `dvd_self_and_chain`: prove the pair `a ∣ a ∧ a ∣ c` with the angle brackets `⟨ , ⟩` (typed `\<` and `\>`), one term per half.
3. `dvd_four`: this chain is joined from the far end. The term names `hbd : b ∣ d` with `have`, and its proof is the GAP; after it, `show a ∣ d from` restates the goal and the last step is supplied. Write the term of type `b ∣ d`.

The grader checks what each proof proves, not its mode: a `by` block passes too, so "with no `by`" is a self-check until the engine can grade it. `trivial` is turned off for this item. Each theorem has a witness at the end of the file: the theorem applied to concrete numbers, with `decide` checking each link.

This is the math variant. The code variant, 04-05-ex2, practises the same skill on the share service; do either.

Repo path: `chapters/04-the-proof-state/exercises/05-ex2m-chain-as-a-term/ChainAsTerm.lean`

Done when: `./prove check 04-05-ex2m` prints "goal met: pass".
