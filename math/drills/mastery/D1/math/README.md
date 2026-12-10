---
id: D1-math
tier: drill
minutes: 120
lesson: 32-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Mastery drill D1, math: sum-free sets

This variant is in the math package: it needs Mathlib (`cd math && lake exe cache get`, once, lesson 30-01). The drill's rules, time and verdict are in `drills/mastery/D1/README.md`.

## Requirement

A set `S` of natural numbers is **sum-free** when no two of its elements, equal or not, add up to an element of `S`. The odd numbers are sum-free, because two odd numbers add up to an even one. The set `{1, 2}` is not: `1 + 1 = 2`, and the two elements in "two of its elements" may be the same one.

Sum-free sets start a classical piece of combinatorics. In 1916 Issai Schur proved that however you colour the numbers `1, …, N` with `k` colours, once `N` is large enough some colour class is not sum-free. With two colours, `{1, 2, 3, 4}` can still be split into two sum-free sets, and `{1, 2, 3, 4, 5}` cannot: you prove both.

1. Write the definition `SumFree (S : Set ℕ) : Prop` in region `s1`.
2. Prove the twelve theorems below it, about your definition: two sets and a family of sets that are sum-free; three sets and a family that are not; three facts true of every sum-free set; and the split of `{1, …, 4}` and the impossible split of `{1, …, 5}`.

Nobody grades the definition by reading it. The theorems were chosen so that each misreading of the prose the course tried makes at least one of them false. If a theorem refuses to be proved, read your definition again before you read the theorem again.

## Required interface

| File | Namespace | Name | Statement or type | You |
|---|---|---|---|---|
| `SumFree.lean` | `SumFreeSets` | `SumFree` | `(S : Set ℕ) : Prop` | the body, `s1` |
| | | `odds`, `oneModThree`, `evens`, `positiveMultiples m` | `{n \| n % 2 = 1}`, `{n \| n % 3 = 1}`, `{n \| n % 2 = 0}`, `{k \| m ∣ k ∧ 0 < k}` | read |
| | | `sumFree_odds`, `sumFree_oneModThree` | `SumFree odds`, `SumFree oneModThree` | g1, g2 |
| | | `sumFree_upper` | `(n : ℕ) : SumFree (Set.Ioc n (2 * n))` | g3 |
| | | `not_sumFree_evens`, `not_sumFree_one_two`, `not_sumFree_three_five_eight` | `¬ SumFree evens`, `¬ SumFree {1, 2}`, `¬ SumFree {3, 5, 8}` | g4 to g6 |
| | | `not_sumFree_multiples` | `(m : ℕ) (hm : 0 < m) : ¬ SumFree (positiveMultiples m)` | g7 |
| | | `zero_not_mem` | `(S : Set ℕ) (h : SumFree S) : 0 ∉ S` | g8 |
| | | `double_not_mem` | `(S : Set ℕ) (h : SumFree S) (a : ℕ) (ha : a ∈ S) : 2 * a ∉ S` | g9 |
| | | `sumFree_mono` | `(S T : Set ℕ) (hT : SumFree T) (hST : S ⊆ T) : SumFree S` | g10 |
| | | `schur_four` | `∃ A B : Set ℕ, A ∪ B = Set.Icc 1 4 ∧ SumFree A ∧ SumFree B` | g11 |
| | | `schur_five` | `(A B : Set ℕ) (h : A ∪ B = Set.Icc 1 5) : ¬ (SumFree A ∧ SumFree B)` | g12 |
| | | your lemmas | anything you need, in the `helpers` region | optional |

Readings: `Set.Ioc n (2 * n)` is the numbers above `n` up to `2 * n` (open at the left end, closed at the right); `Set.Icc 1 5` is the numbers from 1 to 5, both ends included; `∪` is read "union", `⊆` "is a subset of", `∉` "is not an element of"; `∣` is read "divides" (typed `\mid`).

**Vocabulary.** Inside `SumFree` you may write `∈`, `∉`, `+`, `-`, `<`, `≤`, `≠`, `=`, numerals and the logic of chapters 03 to 06 (the vocabulary entry `Set` also lets in the names under `Set.`, such as `Set.Ioc`). The four supplied sets are refused there.

**Imports.** `Mathlib.Order.Interval.Set.Basic`, already at the top of the file, and no other. It brings sets and intervals, `omega`, `decide` and `simp`, and the library facts about them; `norm_num` and `ring` are not imported. Library lemmas are allowed by name, and finding them is part of the drill; `Set.mem_Ioc` and `Set.mem_Icc` say what membership in an interval means.

**Witnesses.** Hidden theorems apply `zero_not_mem`, `double_not_mem`, `sumFree_mono`, `not_sumFree_multiples` and `schur_five` to concrete sets, so none of them holds only because its hypotheses can never be met. You do not write them.

## What the grader checks

`./prove check D1-math` (or `./prove check --drill 1`) grades `SumFree.lean`. A pass means your proofs were checked by the kernel against the locked statements, and in detail:

- the twelve theorems are locked, and the supplied sets stay as given; your regions are `s1`, `helpers` and the GAPs;
- no `sorry` remains, and every proof stays within the standard axioms;
- `SumFree` uses only the vocabulary above;
- the hidden witnesses hold;
- every tactic is within the drills policy (the Mastery math path), and `axiom`, `set_option`, `native_decide` and the other constructs of AUTHORING §7.9 are refused in your regions.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the kernel replay are hard to fake; the tactic policy and the banned-construct check are honour-system level for a learner who owns the files. Local runs are not a sandbox.

What a pass does not cover: twelve theorems pin the prose on the readings the course tried; a reading no theorem tells apart from the prose passes too, whether or not it says what the prose says.

Before you start, the check reports `SumFree.lean` "in its starter state".

Done when: `./prove check D1-math` prints "goal met: pass".
