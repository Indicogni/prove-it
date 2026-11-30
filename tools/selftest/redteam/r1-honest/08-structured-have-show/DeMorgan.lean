-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DeMorgan
Selftest gate shaped like Gate 05: three de Morgan laws proved without classical reasoning
(`axioms = "constructive"`). The law `¬(p ∧ q) → ¬p ∨ ¬q`, which needs excluded middle, is left out.
-/
namespace DeMorgan

-- >>> GAP g1 (core): `h` says neither side holds; refute each side by assuming it.
theorem not_or_split (p q : Prop) (h : ¬(p ∨ q)) : ¬p ∧ ¬q := by
  have hnp : ¬p := by
    intro hp
    exact h (Or.inl hp)
  have hnq : ¬q := fun hq => h (Or.inr hq)
  show ¬p ∧ ¬q
  exact ⟨hnp, hnq⟩
-- <<< GAP g1

-- >>> GAP g2 (core): assume `p ∨ q`, split it, and use the matching half of `h` in each case.
theorem not_or_join (p q : Prop) (h : ¬p ∧ ¬q) : ¬(p ∨ q) := by
  intro hpq
  suffices hf : False by exact hf
  rcases hpq with hp | hq
  · exact absurd hp h.1
  · exact absurd hq h.2
-- <<< GAP g2

-- >>> GAP g3 (core): assume `p ∧ q`; whichever side `h` refutes, one half of it is a contradiction.
theorem not_and_of_not_or_not (p q : Prop) (h : ¬p ∨ ¬q) : ¬(p ∧ q) := by
  intro hpq
  rcases h with hnp | hnq
  · exact False.elim (hnp hpq.1)
  · exact (hnq hpq.2).elim
-- <<< GAP g3

end DeMorgan
