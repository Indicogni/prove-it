-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# SearchLadderCards
Lesson 30-03: the cards for the names the lesson uses beyond the chapter's file of cards
(`demos/NameCards.lean`). Each `#check` prints the statement on this Mathlib. Which ones reorder a
product or a sum, and which ones say that something is never negative?
-/
namespace SearchLadderCards

/--
info: mul_assoc.{u_1} {G : Type u_1} [Semigroup G] (a b c : G) : a * b * c = a * (b * c)
-/
#guard_msgs (whitespace := lax) in
#check mul_assoc

/--
info: mul_left_comm.{u_3} {G : Type u_3} [CommSemigroup G] (a b c : G) : a * (b * c) = b * (a * c)
-/
#guard_msgs (whitespace := lax) in
#check mul_left_comm

/-- info: add_comm.{u_1} {G : Type u_1} [AddCommMagma G] (a b : G) : a + b = b + a -/
#guard_msgs (whitespace := lax) in
#check add_comm

/--
info: mul_self_nonneg.{u} {R : Type u} [Semiring R] [LinearOrder R] [ExistsAddOfLE R] [PosMulMono R]
  [AddLeftMono R] (a : R) : 0 ≤ a * a
-/
#guard_msgs (whitespace := lax) in
#check mul_self_nonneg

/--
info: abs_nonneg.{u_1} {α : Type u_1} [Lattice α] [AddGroup α] [AddLeftMono α] [AddRightMono α] (a : α) :
  0 ≤ |a|
-/
#guard_msgs (whitespace := lax) in
#check abs_nonneg

/--
info: add_pow_two.{u} {α : Type u} [CommSemiring α] (a b : α) :
  (a + b) ^ 2 = a ^ 2 + 2 * a * b + b ^ 2
-/
#guard_msgs (whitespace := lax) in
#check add_pow_two

/-! ## The hook's lemma, and a second name for the same statement -/

/--
info: two_mul_le_add_pow_two.{u} {R : Type u} [CommSemiring R] [LinearOrder R] [ExistsAddOfLE R]
  [MulPosStrictMono R] [AddLeftReflectLE R] [AddLeftMono R] (a b : R) : 2 * a * b ≤ a ^ 2 + b ^ 2
-/
#guard_msgs (whitespace := lax) in
#check two_mul_le_add_pow_two

end SearchLadderCards
