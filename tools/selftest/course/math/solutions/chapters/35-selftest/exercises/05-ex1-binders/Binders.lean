-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.BigOperators.Group.Finset.Defs
import Mathlib.Order.Filter.AtTopBot.Defs
import Mathlib.Data.Set.Defs
import Mathlib.Data.Fintype.Basic
import Mathlib.Tactic.Push
import Mathlib.Tactic.Linter.Style
/-!
# Binders
Selftest item in the math package at lesson 35-05: the learner's lines write `∑ x ∈ s, f x` and
`∑ x : α, f x` with their binders, `∀ᶠ n in Filter.atTop, p n`, `{x | p x}`, `push Not` and the
tactic `show` (which parses as Mathlib's `show` under these imports).
-/
namespace Binders

-- >>> GAP g1 (core): name the sum, restate the goal, close it.
theorem sum_le (s : Finset ℕ) (h : ∑ i ∈ s, i ≤ 3) : ∑ i ∈ s, i ≤ 3 := by
  have h2 : ∑ i ∈ s, i ≤ 3 := h
  show ∑ j ∈ s, j ≤ 3
  exact h2
-- <<< GAP g1

-- >>> GAP g2 (core): the same over a whole finite type.
theorem sum_univ (f : Fin 3 → ℕ) (h : ∑ i, f i = 0) : ∑ i, f i = 0 := by
  have h2 : ∑ i, f i = 0 := h
  exact h2
-- <<< GAP g2

-- >>> GAP g3 (core): restate the eventually-fact.
theorem ev (p : ℕ → Prop) (h : ∀ᶠ n in Filter.atTop, p n) : ∀ᶠ n in Filter.atTop, p n := by
  have h2 : ∀ᶠ m in Filter.atTop, p m := h
  exact h2
-- <<< GAP g3

-- >>> GAP g4 (core): membership in a set written with set-builder notation.
theorem setb (s : Set ℕ) (x : ℕ) (h : x ∈ s) : x ∈ {y : ℕ | y ∈ s} := by
  have h2 : x ∈ {y : ℕ | y ∈ s} := h
  exact h2
-- <<< GAP g4

-- >>> GAP g5 (core): move the negation inward.
theorem pn (p : ℕ → Prop) (h : ¬ ∀ n, p n) : ∃ n, ¬ p n := by
  push Not at h
  exact h
-- <<< GAP g5

end Binders
