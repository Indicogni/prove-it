-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# GuessCards
Lesson 30-02: more cards beside `NameCards.lean`. Two guesses for the positivity of a product that
follow a rule of thumb, an order lemma the exercises use, and `add_pos` used on the statement its
name suggests. Which guesses exist on the course's pin, and what do they state?
-/
namespace GuessCards

/-! ## Guesses for "a product of two positive numbers is positive" -/

/-- error: Unknown identifier `pos_pos_mul_pos` -/
#guard_msgs in
#check pos_pos_mul_pos

/-- error: Unknown identifier `mul_pos_of_pos_of_pos` -/
#guard_msgs in
#check mul_pos_of_pos_of_pos

/-! ## Two inequalities each way give an equation -/

/-- info: le_antisymm.{u_1} {α : Type u_1} [PartialOrder α] {a b : α} : a ≤ b → b ≤ a → a = b -/
#guard_msgs in
#check le_antisymm

/-! ## `add_pos`, used for a sum of two positive numbers -/

/-- `add_pos` with its first argument about `x` and its second about `y`. -/
example (x y : ℝ) (hx : 0 < x) (hy : 0 < y) : 0 < x + y :=
  add_pos hx hy

end GuessCards
