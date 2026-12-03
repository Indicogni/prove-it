-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# NeighbourCards
Lesson 30-03: the cards of lemmas that sit beside each other in Mathlib's source. Next to
`two_mul_le_add_sq`, and next to a `<` lemma: what does each neighbour state?
-/
namespace NeighbourCards

/--
info: four_mul_le_sq_add.{u} {R : Type u} [CommSemiring R] [LinearOrder R] [ExistsAddOfLE R] [MulPosStrictMono R]
  [AddLeftReflectLE R] [AddLeftMono R] (a b : R) : 4 * a * b ≤ (a + b) ^ 2
-/
#guard_msgs (whitespace := lax) in
#check four_mul_le_sq_add

/--
info: mul_neg_iff.{u} {R : Type u} [Ring R] [LinearOrder R] {a b : R} [PosMulStrictMono R] [MulPosStrictMono R]
  [AddLeftStrictMono R] : a * b < 0 ↔ 0 < a ∧ b < 0 ∨ a < 0 ∧ 0 < b
-/
#guard_msgs (whitespace := lax) in
#check mul_neg_iff

/--
info: mul_nonpos_iff.{u} {R : Type u} [Ring R] [LinearOrder R] {a b : R} [MulPosStrictMono R] [PosMulStrictMono R]
  [AddLeftMono R] : a * b ≤ 0 ↔ 0 ≤ a ∧ b ≤ 0 ∨ a ≤ 0 ∧ 0 ≤ b
-/
#guard_msgs (whitespace := lax) in
#check mul_nonpos_iff

/-- info: or_comm {a b : Prop} : a ∨ b ↔ b ∨ a -/
#guard_msgs in
#check or_comm

-- The `≤` version with its two cases in the other order, as written in exercise 30-03-ex3.
/-- error: `exact?` could not close the goal. Try `apply?` to see partial suggestions. -/
#guard_msgs in
example (a b : ℝ) : a * b ≤ 0 ↔ a ≤ 0 ∧ 0 ≤ b ∨ 0 ≤ a ∧ b ≤ 0 := by
  exact?

end NeighbourCards
