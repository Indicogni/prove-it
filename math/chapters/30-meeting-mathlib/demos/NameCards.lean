-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# NameCards
The chapter's file of cards: each Mathlib name the lessons decode, with the statement `#check`
prints for it on the course's pin. Long cards compare with `whitespace := lax`, because the
editor and `./prove` break long lines at different widths. Sections follow the lesson that first
shows each card.
-/
namespace NameCards

/-! ## 30-03: the hook's name (found by the search); 30-02: two neighbours -/

/--
info: two_mul_le_add_sq.{u} {R : Type u} [CommSemiring R] [LinearOrder R] [ExistsAddOfLE R]
  [MulPosStrictMono R] [AddLeftReflectLE R] [AddLeftMono R] (a b : R) : 2 * a * b ≤ a ^ 2 + b ^ 2
-/
#guard_msgs (whitespace := lax) in
#check two_mul_le_add_sq

/--
info: four_mul_le_sq_add.{u} {R : Type u} [CommSemiring R] [LinearOrder R] [ExistsAddOfLE R]
  [MulPosStrictMono R] [AddLeftReflectLE R] [AddLeftMono R] (a b : R) : 4 * a * b ≤ (a + b) ^ 2
-/
#guard_msgs (whitespace := lax) in
#check four_mul_le_sq_add

/-- info: add_sq.{u} {α : Type u} [CommSemiring α] (a b : α) : (a + b) ^ 2 = a ^ 2 + 2 * a * b + b ^ 2 -/
#guard_msgs (whitespace := lax) in
#check add_sq

/-! ## 30-02: operations, in the order they are written -/

/-- info: mul_comm.{u_1} {G : Type u_1} [CommMagma G] (a b : G) : a * b = b * a -/
#guard_msgs in
#check mul_comm

/-- info: two_mul.{u} {α : Type u} [NonAssocSemiring α] (n : α) : 2 * n = n + n -/
#guard_msgs in
#check two_mul

/--
info: List.length_append.{u} {α : Type u} {as bs : List α} : (as ++ bs).length = as.length + bs.length
-/
#guard_msgs (whitespace := lax) in
#check List.length_append

/-! ## 30-02: `pos` and `nonneg` -/

/--
info: mul_pos.{u_1} {α : Type u_1} [MulZeroClass α] {a b : α} [Preorder α] [PosMulStrictMono α]
  (ha : 0 < a) (hb : 0 < b) : 0 < a * b
-/
#guard_msgs (whitespace := lax) in
#check mul_pos

/--
info: sq_nonneg.{u} {R : Type u} [Semiring R] [LinearOrder R] [ExistsAddOfLE R] [PosMulMono R]
  [AddLeftMono R] (a : R) : 0 ≤ a ^ 2
-/
#guard_msgs (whitespace := lax) in
#check sq_nonneg

/--
info: add_pos.{u_1} {α : Type u_1} {a b c : α} [AddZeroClass α] [Preorder α] [AddLeftStrictMono α] (hbc : b < c)
  (ha : 0 < a) : b < c + a
-/
#guard_msgs (whitespace := lax) in
#check add_pos

/-! ## 30-02: `_of_` names the hypotheses, in order -/

/--
info: lt_of_le_of_lt.{u_1} {α : Type u_1} [Preorder α] {a b c : α} (hab : a ≤ b) (hbc : b < c) : a < c
-/
#guard_msgs (whitespace := lax) in
#check lt_of_le_of_lt

/-- info: le_of_lt.{u_1} {α : Type u_1} [Preorder α] {a b : α} (hab : a < b) : a ≤ b -/
#guard_msgs in
#check le_of_lt

/-! ## 30-02: `_iff`, and an iff without it -/

/--
info: max_le.{u_1} {α : Type u_1} [LinearOrder α] {a b c : α} (h₁ : a ≤ c) (h₂ : b ≤ c) : max a b ≤ c
-/
#guard_msgs (whitespace := lax) in
#check max_le

/--
info: max_le_iff.{u_1} {α : Type u_1} [LinearOrder α] {a b c : α} : max a b ≤ c ↔ a ≤ c ∧ b ≤ c
-/
#guard_msgs (whitespace := lax) in
#check max_le_iff

/--
info: sub_nonneg.{u} {α : Type u} [AddGroup α] [LE α] [AddRightMono α] {a b : α} : 0 ≤ a - b ↔ b ≤ a
-/
#guard_msgs (whitespace := lax) in
#check sub_nonneg

/-! ## 30-02: `left` and `right`, Mathlib's and core's -/

/--
info: add_le_add_left.{u_1} {α : Type u_1} {b c : α} [Add α] [LE α] [i : AddRightMono α] (bc : b ≤ c)
  (a : α) : b + a ≤ c + a
-/
#guard_msgs (whitespace := lax) in
#check add_le_add_left

/--
info: add_le_add_right.{u_1} {α : Type u_1} {b c : α} [Add α] [LE α] [AddLeftMono α] (bc : b ≤ c)
  (a : α) : a + b ≤ a + c
-/
#guard_msgs (whitespace := lax) in
#check add_le_add_right

/-- info: Nat.add_le_add_left {n m : ℕ} (h : n ≤ m) (k : ℕ) : k + n ≤ k + m -/
#guard_msgs in
#check Nat.add_le_add_left

/-! ## 30-02-st: two cards the lesson does not print -/

/--
info: le_max_iff.{u_1} {α : Type u_1} [LinearOrder α] {a b c : α} : c ≤ max a b ↔ c ≤ a ∨ c ≤ b
-/
#guard_msgs (whitespace := lax) in
#check le_max_iff

/--
info: lt_of_lt_of_le.{u_1} {α : Type u_1} [Preorder α] {a b c : α} (hab : a < b) (hbc : b ≤ c) : a < c
-/
#guard_msgs (whitespace := lax) in
#check lt_of_lt_of_le

/-! ## 30-02: guesses that do not exist on this pin -/

/-- error: Unknown identifier `sq_add_sq_ge_two_mul` -/
#guard_msgs in
#check sq_add_sq_ge_two_mul

/-- error: Unknown identifier `two_mul_le_sq_add_sq` -/
#guard_msgs in
#check two_mul_le_sq_add_sq

end NameCards
