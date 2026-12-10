-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Only an element times itself is checked: `{2, 3, 6}` (where 2 * 3 = 6) would be product-free,
-- and `not_productFree_two_three_six` is false for it.
∀ a ∈ S, a * a ∉ S
theorem refute_not_productFree_two_three_six : ¬ ¬ ProductFreeSets.ProductFree {2, 3, 6} := by
  intro h
  apply h
  intro a ha
  simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at ha ⊢
  rcases ha with rfl | rfl | rfl <;> omega
