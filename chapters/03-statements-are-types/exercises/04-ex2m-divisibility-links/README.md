---
id: 03-04-ex2m
tier: core
minutes: 8
lesson: 03-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Divisibility links

Two claims about divisibility on natural numbers. The library facts you need are `Nat.dvd_refl` (every number divides itself) and `Nat.dvd_trans` (the divisibility chain). Fill both GAPs.

Each proof starts after `by`, so each GAP is one `exact` step: `exact` followed by a value (lesson 03-02). A value written alone after `by`, such as `fun …` or `⟨…, …⟩`, is an error: Lean reads the line as a tactic, and a value is not one.

1. `three_links`: if `a ∣ b`, `b ∣ c` and `c ∣ d`, then `a ∣ d`. The three links arrive as arrows, not as named hypotheses, so the proof is a function of three proofs (lesson 03-02). Write `exact fun h1 h2 h3 => …`, and in place of `…` chain the three proofs with `Nat.dvd_trans` twice.
2. `self_and_link`: from `hab : a ∣ b`, prove `a ∣ a ∧ a ∣ b`. Write `exact ⟨…, …⟩`: the pair in angle brackets, the two halves in the order of the goal.

Each theorem has a witness at the end of the file: the theorem applied to concrete numbers, which `./prove check` proves once your proofs are done.

This is the math variant. The code variant, 03-04-ex2, practises the same skill on batch sizes; do either.

Repo path: `chapters/03-statements-are-types/exercises/04-ex2m-divisibility-links/DivisibilityLinks.lean`

Done when: `./prove check 03-04-ex2m` prints "goal met: pass".
