-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- "Some sum leaves the set" for "no sum stays in it": `{1, 2}` has the sum 2 + 2 = 4 outside it,
-- so `not_sumFree_one_two` is false for it.
∃ a ∈ S, ∃ b ∈ S, a + b ∉ S
theorem refute_not_sumFree_one_two : ¬ ¬ SumFreeSets.SumFree {1, 2} := by
  intro h
  apply h
  exact ⟨2, by simp, 2, by simp, by simp⟩
