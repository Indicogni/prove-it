-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- "Two elements" read as two different elements: an element added to itself is not checked, so
-- `{1, 2}` (where 1 + 1 = 2) would be sum-free, and `not_sumFree_one_two` is false for it.
∀ a ∈ S, ∀ b ∈ S, a ≠ b → a + b ∉ S
theorem refute_not_sumFree_one_two : ¬ ¬ SumFreeSets.SumFree {1, 2} := by
  intro h
  apply h
  intro a ha b hb hab
  simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at ha hb
  rcases ha with rfl | rfl <;> rcases hb with rfl | rfl <;> simp_all
