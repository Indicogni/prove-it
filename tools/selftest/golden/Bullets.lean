-- SPDX-License-Identifier: MIT
-- Golden case: bullets (one kept, one collapsed into its only step), nested bullets,
-- `case` and `next`.
theorem two_goals (p q : Prop) (hp : p) (hq : q) : p ∧ q := by
  constructor
  · exact hp
  · exact hq

theorem nested (p q r : Prop) (hp : p) (hq : q) (hr : r) : p ∧ (q ∧ r) := by
  constructor
  · exact hp
  · constructor
    · exact hq
    · exact hr

theorem cases_next (p q : Prop) (h : p ∨ q) : q ∨ p := by
  cases h
  case inl hp => exact Or.inr hp
  next hq => exact Or.inl hq
