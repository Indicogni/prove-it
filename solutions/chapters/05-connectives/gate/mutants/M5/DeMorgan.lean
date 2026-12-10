-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DeMorgan
Gate 05: the de Morgan family for two propositions `p` and `q`. The three constructive laws,
and the iff built from two of them, need only the moves of 05-01 to 05-04, so their proofs use
no axiom at all. The classical law, from `¬(p ∧ q)` to `¬p ∨ ¬q`, needs a classical principle
(excluded middle is enough); here it enters as the supplied case split on `p` with `by_cases`
(05-06). The laws about `∀` and `∃` are left for chapter 06.
-/
namespace DeMorgan

theorem not_or_split (p q : Prop) (h : ¬(p ∨ q)) : ¬p ∧ ¬q := by
  -- >>> GAP g1 (core): prove ¬p ∧ ¬q from h.
  constructor
  · intro hp
    exact h (Or.inl hp)
  · intro hq
    exact h (Or.inr hq)
  -- <<< GAP g1

theorem not_or_join (p q : Prop) (h : ¬p ∧ ¬q) : ¬(p ∨ q) := by
  -- >>> GAP g2 (core): prove ¬(p ∨ q) from h.
  intro hpq
  obtain ⟨hnp, hnq⟩ := h
  rcases hpq with hp | hq
  · exact hnp hp
  · exact hnq hq
  -- <<< GAP g2

theorem not_or_iff (p q : Prop) : ¬(p ∨ q) ↔ ¬p ∧ ¬q := by
  constructor
  case mp =>
    -- >>> GAP g3 (core): prove the direction ¬(p ∨ q) → ¬p ∧ ¬q.
    intro h
    exact not_or_split p q h
    -- <<< GAP g3
  case mpr =>
    -- >>> GAP g4 (core): prove the direction ¬p ∧ ¬q → ¬(p ∨ q).
    intro h
    exact not_or_join p q h
    -- <<< GAP g4

axiom em' (p : Prop) : p ∨ ¬p

theorem not_and_of_not_or_not (p q : Prop) (h : ¬p ∨ ¬q) : ¬(p ∧ q) := by
  -- >>> GAP g5 (core): prove ¬(p ∧ q) from h.
  intro hpq
  obtain ⟨hp, hq⟩ := hpq
  rcases h with hnp | hnq
  · exact hnp hp
  · exact hnq hq
  -- <<< GAP g5

theorem not_or_not_of_not_and (p q : Prop) (h : ¬(p ∧ q)) : ¬p ∨ ¬q := by
  by_cases hp : p
  · -- the case where p holds
    -- >>> GAP g6 (core): prove ¬p ∨ ¬q from h and hp.
    rcases em' q with hq | hnq
    · exact absurd ⟨hp, hq⟩ h
    · right
      exact hnq
    -- <<< GAP g6
  · -- the case where p fails
    -- >>> GAP g7 (core): prove ¬p ∨ ¬q from hp.
    left
    exact hp
    -- <<< GAP g7

end DeMorgan
