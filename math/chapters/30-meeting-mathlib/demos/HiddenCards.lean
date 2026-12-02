-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# HiddenCards
Lesson 30-05: the cards of the names that move a cast, turn `≥` into `≤`, or cross between a
set and `<`. Each `#check` prints what the name states on the course's pin. Long cards
compare with `whitespace := lax`, because the editor and `./prove` break long lines at different
widths.
-/
namespace HiddenCards

/-! ## Casts of sums, products, powers and numerals -/

/-- info: Nat.cast_mul.{u_1} {α : Type u_1} [NonAssocSemiring α] (m n : ℕ) : ↑(m * n) = ↑m * ↑n -/
#guard_msgs (whitespace := lax) in
#check Nat.cast_mul

/--
info: Nat.cast_ofNat.{u_1} {R : Type u_1} {n : ℕ} [NatCast R] [n.AtLeastTwo] :
  ↑(OfNat.ofNat n) = OfNat.ofNat n
-/
#guard_msgs (whitespace := lax) in
#check Nat.cast_ofNat

/-- info: Nat.cast_add.{u_1} {R : Type u_1} [AddMonoidWithOne R] (m n : ℕ) : ↑(m + n) = ↑m + ↑n -/
#guard_msgs (whitespace := lax) in
#check Nat.cast_add

/-- info: Nat.cast_pow.{u_1} {α : Type u_1} [Semiring α] (m n : ℕ) : ↑(m ^ n) = ↑m ^ n -/
#guard_msgs (whitespace := lax) in
#check Nat.cast_pow

-- `simp?` on the cast inequality of the lesson: which `simp only` list does it print?
/--
info: Try this:
  [apply] simp only [Nat.cast_mul, Nat.cast_ofNat]
-/
#guard_msgs in
example (m n : ℕ) : ((2 * m * n : ℕ) : ℝ) ≤ (m : ℝ) ^ 2 + (n : ℝ) ^ 2 := by
  simp?
  exact two_mul_le_add_sq (m : ℝ) n

/-! ## Casts of comparisons and differences -/

/--
info: Nat.cast_le.{u_1} {α : Type u_1} [AddMonoidWithOne α] [PartialOrder α] [AddLeftMono α]
  [ZeroLEOneClass α] [CharZero α] {m n : ℕ} : ↑m ≤ ↑n ↔ m ≤ n
-/
#guard_msgs (whitespace := lax) in
#check Nat.cast_le

/--
info: Nat.cast_sub.{u} {R : Type u} [AddGroupWithOne R] {m n : ℕ} (h : m ≤ n) :
  ↑(n - m) = ↑n - ↑m
-/
#guard_msgs (whitespace := lax) in
#check Nat.cast_sub

/-! ## `≥` and `≤`, `Finset` and `<` -/

/-- info: ge_iff_le.{u_1} {α : Type u_1} [LE α] {x y : α} : x ≥ y ↔ y ≤ x -/
#guard_msgs (whitespace := lax) in
#check ge_iff_le

/-- info: Finset.mem_range {n m : ℕ} : m ∈ Finset.range n ↔ m < n -/
#guard_msgs (whitespace := lax) in
#check Finset.mem_range

/-- info: Set.mem_Iio.{u_1} {α : Type u_1} [Preorder α] {b x : α} : x ∈ Set.Iio b ↔ x < b -/
#guard_msgs (whitespace := lax) in
#check Set.mem_Iio

/-! ## A finite set is data: Lean can list it and add up its members -/

#eval Finset.range 5 -- @at f1

#eval (Finset.range 5).sum id -- @at f2

/-! ## Primes: Mathlib's definition, the general notions, and two bridges -/

/-- info: Irreducible.{u_1} {M : Type u_1} [Monoid M] (p : M) : Prop -/
#guard_msgs in
#check Irreducible

/-- info: Prime.{u_1} {M : Type u_1} [CommMonoidWithZero M] (p : M) : Prop -/
#guard_msgs in
#check Prime

/-- info: Nat.prime_iff {p : ℕ} : Nat.Prime p ↔ Prime p -/
#guard_msgs in
#check Nat.prime_iff

end HiddenCards
