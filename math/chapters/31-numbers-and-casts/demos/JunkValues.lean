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
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Analysis.SpecialFunctions.Log.Basic

/-!
# JunkValues
Lesson 31-04: division by zero, the inverse of zero, the square root of a negative number and the
logarithm of zero and of a negative number, in the number systems of this chapter; the cards of
the square root, logarithm and inverse laws behind them; then the `#check` cards of four laws of
division.
-/
namespace JunkValues

/-- info: 0 -/
#guard_msgs in
#eval (7 : ℕ) / 0

/-- info: 0 -/
#guard_msgs in
#eval (7 : ℤ) / 0

/-- info: 0 -/
#guard_msgs in
#eval (1 : ℚ) / 0

/-- info: 0 -/
#guard_msgs in
#eval (0 : ℚ)⁻¹

theorem real_div_zero : (1 : ℝ) / 0 = 0 :=
  div_zero 1

theorem sqrt_neg_one : Real.sqrt (-1) = 0 :=
  Real.sqrt_eq_zero'.mpr (by norm_num)

theorem log_zero : Real.log 0 = 0 :=
  Real.log_zero

theorem log_neg_two : Real.log (-2) = Real.log 2 :=
  Real.log_neg_eq_log 2

/-- info: Real.sqrt_eq_zero' {x : ℝ} : √x = 0 ↔ x ≤ 0 -/
#guard_msgs (whitespace := lax) in
#check Real.sqrt_eq_zero'

/-- info: Real.log_neg_eq_log (x : ℝ) : Real.log (-x) = Real.log x -/
#guard_msgs (whitespace := lax) in
#check Real.log_neg_eq_log

/-- info: GroupWithZero.inv_zero.{u} {G₀ : Type u} [self : GroupWithZero G₀] : 0⁻¹ = 0 -/
#guard_msgs (whitespace := lax) in
#check GroupWithZero.inv_zero

/-- info: sub_ne_zero.{u_3} {G : Type u_3} [AddGroup G] {a b : G} : a - b ≠ 0 ↔ a ≠ b -/
#guard_msgs (whitespace := lax) in
#check sub_ne_zero

/-- info: div_zero.{u_2} {G₀ : Type u_2} [GroupWithZero G₀] (a : G₀) : a / 0 = 0 -/
#guard_msgs (whitespace := lax) in
#check div_zero

/-- info: div_self.{u_3} {G₀ : Type u_3} [GroupWithZero G₀] {a : G₀} (h : a ≠ 0) : a / a = 1 -/
#guard_msgs (whitespace := lax) in
#check div_self

/--
info: div_mul_cancel₀.{u_3} {G₀ : Type u_3} [GroupWithZero G₀] {b : G₀} (a : G₀) (h : b ≠ 0) :
  a / b * b = a
-/
#guard_msgs (whitespace := lax) in
#check div_mul_cancel₀

/-- info: add_div.{u_1} {K : Type u_1} [DivisionSemiring K] (a b c : K) : (a + b) / c = a / c + b / c -/
#guard_msgs (whitespace := lax) in
#check add_div

end JunkValues
