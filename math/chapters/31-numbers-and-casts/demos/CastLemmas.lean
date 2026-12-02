-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Zify
import Mathlib.Tactic.Qify
import Mathlib.Tactic.Lift
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.GCongr
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.NthRewrite
import Mathlib.Data.ZMod.Defs
import Mathlib.Data.Nat.Cast.Field

/-!
# CastLemmas
Lesson 31-02: the `#check` cards of the cast lemmas the lesson names. Which operations does a
cast pass through freely, and which need a fact first? Last, the cast of 5 into the integers
modulo 5, a target where different natural numbers can land on the same value.
-/
namespace CastLemmas

/-- info: Nat.cast_add.{u_1} {R : Type u_1} [AddMonoidWithOne R] (m n : ℕ) : ↑(m + n) = ↑m + ↑n -/
#guard_msgs (whitespace := lax) in
#check Nat.cast_add

/-- info: Nat.cast_mul.{u_1} {α : Type u_1} [NonAssocSemiring α] (m n : ℕ) : ↑(m * n) = ↑m * ↑n -/
#guard_msgs (whitespace := lax) in
#check Nat.cast_mul

/--
info: Nat.cast_sub.{u} {R : Type u} [AddGroupWithOne R] {m n : ℕ} (h : m ≤ n) :
  ↑(n - m) = ↑n - ↑m
-/
#guard_msgs (whitespace := lax) in
#check Nat.cast_sub

/--
info: Nat.cast_div.{u_1} {K : Type u_1} [DivisionSemiring K] {m n : ℕ} (hnm : n ∣ m) (hn : ↑n ≠ 0) :
  ↑(m / n) = ↑m / ↑n
-/
#guard_msgs (whitespace := lax) in
#check Nat.cast_div

/-- info: Int.cast_natCast.{u} {R : Type u} [AddGroupWithOne R] (n : ℕ) : ↑↑n = ↑n -/
#guard_msgs (whitespace := lax) in
#check Int.cast_natCast

/--
info: Nat.cast_inj.{u_1} {R : Type u_1} [AddMonoidWithOne R] [CharZero R] {m n : ℕ} :
  ↑m = ↑n ↔ m = n
-/
#guard_msgs (whitespace := lax) in
#check Nat.cast_inj

/--
info: Nat.cast_le.{u_1} {α : Type u_1} [AddMonoidWithOne α] [PartialOrder α] [AddLeftMono α]
  [ZeroLEOneClass α] [CharZero α] {m n : ℕ} : ↑m ≤ ↑n ↔ m ≤ n
-/
#guard_msgs (whitespace := lax) in
#check Nat.cast_le

/-- info: 0 -/
#guard_msgs in
#eval ((5 : ℕ) : ZMod 5)

end CastLemmas
