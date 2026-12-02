-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
/-!
# UnionSwap
Warm-up for lesson 32-02. A worked inclusion is supplied: every element of `s ∩ t` is in `t ∩ s`.
Adapt its moves to two new inclusions, one about a union and one about a difference. Each
statement is about sets of any type, not about how membership is computed.
-/
namespace UnionSwap

/-- Worked: take `x ∈ s ∩ t` apart into its two halves, then build `x ∈ t ∩ s` from them in the
other order. -/
theorem inter_swap_sub {α : Type*} (s t : Set α) : s ∩ t ⊆ t ∩ s := by
  rintro x ⟨hs, ht⟩
  exact ⟨ht, hs⟩

/-- Every element of `s ∪ t` is in `t ∪ s`. -/
theorem union_swap_sub {α : Type*} (s t : Set α) : s ∪ t ⊆ t ∪ s := by
  -- >>> GAP g1 (warm-up): every element of s ∪ t is in t ∪ s.
  rintro x (hs | ht)
  · exact Or.inr hs
  · exact Or.inl ht
  -- <<< GAP g1

/-- Every element of `s \ t` is in `s`. -/
theorem diff_sub_self {α : Type*} (s t : Set α) : s \ t ⊆ s := by
  -- >>> GAP g2 (warm-up): every element of s \ t is in s.
  rintro x ⟨hs, _⟩
  exact hs
  -- <<< GAP g2

end UnionSwap
