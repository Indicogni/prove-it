-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
/-!
# DiffInterSub
Lesson 32-02: the last formula of the Truth Table lab, as a law of sets. An element of `s` that is
not in both `t` and `u` is missing from `t` or missing from `u`. The goal is an "or": which side
can the proof pick, and what does it have to know first?
-/
namespace DiffInterSub

/-- Taking away `t ∩ u` from `s` leaves only points that taking away `t` or taking away `u`
leaves. -/
theorem diff_inter_sub {α : Type*} (s t u : Set α) : s \ (t ∩ u) ⊆ (s \ t) ∪ (s \ u) := by
  rintro x ⟨hs, htu⟩
  by_cases ht : x ∈ t
  · exact Or.inr ⟨hs, fun hu => htu ⟨ht, hu⟩⟩
  · exact Or.inl ⟨hs, ht⟩

/-- info: 'DiffInterSub.diff_inter_sub' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms diff_inter_sub

end DiffInterSub
