-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Only an element added to itself is checked: `{3, 5, 8}` (where 3 + 5 = 8) would be sum-free, and
-- `not_sumFree_three_five_eight` is false for it.
∀ a ∈ S, a + a ∉ S
theorem refute_not_sumFree_three_five_eight : ¬ ¬ SumFreeSets.SumFree {3, 5, 8} := by
  intro h
  apply h
  intro a ha
  simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at ha ⊢
  omega
