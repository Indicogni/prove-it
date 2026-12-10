-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- "Some product leaves the set" for "no product stays in it": `{2, 4}` has the product 4 * 4 = 16
-- outside it, so `not_productFree_two_four` is false for it.
∃ a ∈ S, ∃ b ∈ S, a * b ∉ S
theorem refute_not_productFree_two_four : ¬ ¬ ProductFreeSets.ProductFree {2, 4} := by
  intro h
  apply h
  exact ⟨4, by simp, 4, by simp, by simp⟩
