-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Pairs with the smaller element first, `a < b`, which leaves out an element added to itself:
-- `{1, 2}` would be sum-free, and `not_sumFree_one_two` is false for it.
∀ a ∈ S, ∀ b ∈ S, a < b → a + b ∉ S
theorem refute_not_sumFree_one_two : ¬ ¬ SumFreeSets.SumFree {1, 2} := by
  intro h
  apply h
  intro a ha b hb hab
  simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at ha hb ⊢
  omega
