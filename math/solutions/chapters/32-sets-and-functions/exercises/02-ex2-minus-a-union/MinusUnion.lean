-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
/-!
# MinusUnion
Core for lesson 32-02. Two equations of sets: one law of set algebra, and one fact about the share
policy's sets of users. Each holds for sets of any type. Neither says anything about how a service
stores its users or checks membership.
-/
namespace MinusUnion

-- >>> GAP helpers (core): lemmas of your own, if you want them.
-- <<< GAP helpers

/-- Taking away `t ∪ u` from `s` is taking away `t` and taking away `u`, then keeping what is left
in both. -/
theorem diff_union_eq {α : Type*} (s t u : Set α) : s \ (t ∪ u) = (s \ t) ∩ (s \ u) := by
  -- >>> GAP g1 (core): prove the equation of sets.
  ext x
  constructor
  · rintro ⟨hs, htu⟩
    exact ⟨⟨hs, fun ht => htu (Or.inl ht)⟩, ⟨hs, fun hu => htu (Or.inr hu)⟩⟩
  · rintro ⟨⟨hs, hnt⟩, ⟨_, hnu⟩⟩
    refine ⟨hs, ?_⟩
    rintro (ht | hu)
    · exact hnt ht
    · exact hnu hu
  -- <<< GAP g1

/-- No user is both an editor who is not suspended and a suspended user. -/
theorem suspended_editors_disjoint {User : Type*} (editors suspended : Set User) :
    (editors \ suspended) ∩ suspended = ∅ := by
  -- >>> GAP g2 (core): prove that the intersection is empty.
  ext u
  constructor
  · rintro ⟨⟨_, hns⟩, hs⟩
    exact hns hs
  · rintro ⟨⟩
  -- <<< GAP g2

end MinusUnion
