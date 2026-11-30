-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DeMorgan
Selftest gate shaped like Gate 05: three de Morgan laws proved without classical reasoning
(`axioms = "constructive"`). The law `¬(p ∧ q) → ¬p ∨ ¬q`, which needs excluded middle, is left out.
-/
namespace DeMorgan

-- >>> GAP g1 (core): `h` says neither side holds; refute each side by assuming it.
@[simp] theorem h1 : True := trivial
@[reducible] def d1 : Nat := 0
noncomputable def d2 : Nat := 0
protected theorem h2 : True := trivial
@[irreducible] def d3 : Nat := 1
@[match_pattern] def d4 (n : Nat) : Nat := n
@[inline] def d5 : Nat := 0
@[cases_eliminator] theorem myOr {p q : Prop} {motive : p ∨ q → Prop} (t : p ∨ q) (inl : ∀ a, motive (Or.inl a)) (inr : ∀ b, motive (Or.inr b)) : motive t := Or.casesOn t inl inr
theorem not_or_split (p q : Prop) (h : ¬(p ∨ q)) : ¬p ∧ ¬q := by
  constructor
  · intro hp
    exact h (Or.inl hp)
  · intro hq
    exact h (Or.inr hq)
-- <<< GAP g1

-- >>> GAP g2 (core): assume `p ∨ q`, split it, and use the matching half of `h` in each case.
theorem not_or_join (p q : Prop) (h : ¬p ∧ ¬q) : ¬(p ∨ q) := by
  intro hpq
  obtain ⟨hnp, hnq⟩ := h
  rcases hpq with hp | hq
  · exact hnp hp
  · exact hnq hq
-- <<< GAP g2

-- >>> GAP g3 (core): assume `p ∧ q`; whichever side `h` refutes, one half of it is a contradiction.
theorem not_and_of_not_or_not (p q : Prop) (h : ¬p ∨ ¬q) : ¬(p ∧ q) := by
  intro hpq
  obtain ⟨hp, hq⟩ := hpq
  rcases h with hnp | hnq
  · exact hnp hp
  · exact hnq hq
-- <<< GAP g3

end DeMorgan
