-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AndOrDistrib
Stretch item for chapter 05 (lesson 05-04): "and" distributes over "or". Read in share-policy
words: a signed-in user who is an owner or an editor is a signed-in owner or a signed-in editor,
and back. The statement has no hypotheses, so there is nothing to witness.
-/
namespace AndOrDistrib

/-- The two directions and the take-apart lines are supplied; each GAP builds one goal. -/
theorem and_or_distrib (p q r : Prop) : p ∧ (q ∨ r) ↔ (p ∧ q) ∨ (p ∧ r) := by
  constructor
  case mp =>
    intro h
    obtain ⟨hp, hqr⟩ := h
    rcases hqr with hq | hr
    · -- the case q
      -- >>> GAP g1 (stretch): prove (p ∧ q) ∨ (p ∧ r) from hp and hq.
      exact Or.inl ⟨hp, hq⟩
      -- <<< GAP g1
    · -- the case r
      -- >>> GAP g2 (stretch): prove (p ∧ q) ∨ (p ∧ r) from hp and hr.
      exact Or.inr ⟨hp, hr⟩
      -- <<< GAP g2
  case mpr =>
    intro h
    rcases h with hpq | hpr
    · obtain ⟨hp, hq⟩ := hpq
      -- >>> GAP g3 (stretch): prove p ∧ (q ∨ r) from hp and hq.
      exact ⟨hp, Or.inl hq⟩
      -- <<< GAP g3
    · obtain ⟨hp, hr⟩ := hpr
      -- >>> GAP g4 (stretch): prove p ∧ (q ∨ r) from hp and hr.
      exact ⟨hp, Or.inr hr⟩
      -- <<< GAP g4

end AndOrDistrib
