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
section
variable (p q : Prop)
theorem nand_left (hnp : ¬p) : ¬(p ∧ q) := fun hpq => hnp hpq.1
theorem nand_right (hnq : ¬q) : ¬(p ∧ q) := fun hpq => hnq hpq.2
end

theorem not_and_of_not_or_not (p q : Prop) (h : ¬p ∨ ¬q) : ¬(p ∧ q) := by
  rcases h with hnp | hnq
  · exact nand_left p q hnp
  · exact nand_right p q hnq
-- <<< GAP g3

end DeMorgan
