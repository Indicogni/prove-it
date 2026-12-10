-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Pairs with the smaller element first, `a < b`, which leaves out an element times itself: `{2, 4}`
-- would be product-free, and `not_productFree_two_four` is false for it.
∀ a ∈ S, ∀ b ∈ S, a < b → a * b ∉ S
theorem refute_not_productFree_two_four : ¬ ¬ ProductFreeSets.ProductFree {2, 4} := by
  intro h
  apply h
  intro a ha b hb hab
  simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at ha hb ⊢
  rcases ha with rfl | rfl <;> rcases hb with rfl | rfl <;> omega
