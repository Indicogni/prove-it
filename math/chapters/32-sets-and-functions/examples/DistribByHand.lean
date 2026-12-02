-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
/-!
# DistribByHand
Lesson 32-02, math lens: intersection distributes over union, proved by following one element `x`
through both sides. After `ext x`, what is left to show about `x`? How many goals does each
`rintro` pattern leave? The law is about sets of any type; it says nothing about computing
membership.
-/
namespace DistribByHand

/-- The distributive law: `s ∩ (t ∪ u)` and `(s ∩ t) ∪ (s ∩ u)` have the same elements. -/
theorem inter_union_by_hand {α : Type*} (s t u : Set α) :
    s ∩ (t ∪ u) = (s ∩ t) ∪ (s ∩ u) := by
  ext x -- @at d1 -- @safe
  constructor -- @at d2 -- @safe
  · rintro ⟨hs, ht | hu⟩ -- @at d3 -- @safe
    · left -- @at d4 -- @choice
      exact ⟨hs, ht⟩ -- @at d9 -- @safe
    · right -- @at d5 -- @choice
      exact ⟨hs, hu⟩ -- @at d10 -- @safe
  · rintro (⟨hs, ht⟩ | ⟨hs, hu⟩) -- @at d6 -- @safe
    · exact ⟨hs, Or.inl ht⟩ -- @at d7 -- @safe
    · exact ⟨hs, Or.inr hu⟩ -- @at d8 -- @safe

end DistribByHand
