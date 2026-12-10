---
id: D1-math-twin
tier: drill
minutes: 120
lesson: 32-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Mastery drill D1, math, twin: product-free sets

This variant is in the math package: it needs Mathlib (`cd math && lake exe cache get`, once, lesson 30-01). The drill's rules, time and verdict are in `drills/mastery/D1/README.md`.

## Requirement

A set `S` of natural numbers is **product-free** when no two of its elements, equal or not, multiply to an element of `S`. The numbers that leave remainder 2 on division by 3 are product-free, because the product of two of them leaves remainder 1. The set `{2, 4}` is not: `2 * 2 = 4`, and the two elements in "two of its elements" may be the same one.

The powers of 2 turn products into sums of exponents: `2 ^ a * 2 ^ b = 2 ^ (a + b)`. So the question "can the powers `2, 4, 8, 16, 32` be split into two product-free sets?" is a question about sums in disguise. `{2, 4, 8, 16}` can be split; `{2, 4, 8, 16, 32}` cannot: you prove both.

1. Write the definition `ProductFree (S : Set ℕ) : Prop` in region `s1`.
2. Prove the twelve theorems below it, about your definition: two sets and a family of sets that are product-free; three sets and a family that are not; three facts true of every product-free set; and the two splitting theorems.

Nobody grades the definition by reading it. The theorems were chosen so that each misreading of the prose the course tried makes at least one of them false.

## Required interface

| File | Namespace | Name | Statement or type | You |
|---|---|---|---|---|
| `ProductFree.lean` | `ProductFreeSets` | `ProductFree` | `(S : Set ℕ) : Prop` | the body, `s1` |
| | | `twoModThree`, `twoModFour`, `evens`, `multiplesAboveOne m` | `{n \| n % 3 = 2}`, `{n \| n % 4 = 2}`, `{n \| n % 2 = 0}`, `{k \| m ∣ k ∧ 1 < k}` | read |
| | | `productFree_twoModThree`, `productFree_twoModFour` | `ProductFree twoModThree`, `ProductFree twoModFour` | g1, g2 |
| | | `productFree_upper` | `(n : ℕ) : ProductFree (Set.Ioc n (n * n))` | g3 |
| | | `not_productFree_evens`, `not_productFree_two_four`, `not_productFree_two_three_six` | `¬ ProductFree evens`, `¬ ProductFree {2, 4}`, `¬ ProductFree {2, 3, 6}` | g4 to g6 |
| | | `not_productFree_multiples` | `(m : ℕ) (hm : 1 < m) : ¬ ProductFree (multiplesAboveOne m)` | g7 |
| | | `one_not_mem` | `(S : Set ℕ) (h : ProductFree S) : 1 ∉ S` | g8 |
| | | `square_not_mem` | `(S : Set ℕ) (h : ProductFree S) (a : ℕ) (ha : a ∈ S) : a * a ∉ S` | g9 |
| | | `productFree_mono` | `(S T : Set ℕ) (hT : ProductFree T) (hST : S ⊆ T) : ProductFree S` | g10 |
| | | `split_four` | `∃ A B : Set ℕ, A ∪ B = {2, 4, 8, 16} ∧ ProductFree A ∧ ProductFree B` | g11 |
| | | `split_five` | `(A B : Set ℕ) (h : A ∪ B = {2, 4, 8, 16, 32}) : ¬ (ProductFree A ∧ ProductFree B)` | g12 |
| | | your lemmas | anything you need, in the `helpers` region | optional |

Readings: `Set.Ioc n (n * n)` is the numbers above `n` up to `n * n`; `∪` is read "union", `⊆` "is a subset of", `∉` "is not an element of"; `∣` is read "divides" (typed `\mid`).

**Vocabulary.** Inside `ProductFree` you may write `∈`, `∉`, `*`, `/`, `∣`, `<`, `≤`, `≠`, `=`, numerals and the logic of chapters 03 to 06 (the vocabulary entry `Set` also lets in the names under `Set.`). The four supplied sets are refused there.

**Imports.** `Mathlib.Order.Interval.Set.Basic` and `Mathlib.Tactic.Linarith`, already at the top of the file, and no other: sets, intervals, `omega`, `decide`, `simp`, `linarith` and `nlinarith`, and the library facts about them. `omega` does not multiply two unknowns; `nlinarith` does, so a bound on a product costs no more here than a bound on a sum costs in the primary.

**Witnesses.** Hidden theorems apply `one_not_mem`, `square_not_mem`, `productFree_mono`, `not_productFree_multiples` and `split_five` to concrete sets. You do not write them.

## What the grader checks

`./prove check D1-math-twin` (or `./prove check --drill 1 --twin`) grades `ProductFree.lean`, with the same checks as the primary: locked statements and supplied sets, no `sorry` and the standard axioms, the vocabulary, the hidden witnesses, the drills policy and the banned constructs. A pass means your proofs were checked by the kernel against the locked statements. The tactic policy and the banned-construct check are honour-system level; local runs are not a sandbox.

Before you start, the check reports `ProductFree.lean` "in its starter state".

Done when: `./prove check D1-math-twin` prints "goal met: pass".
