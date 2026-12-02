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

/-!
# GcongrBuildsATerm
Lesson 31-05: `gcongr` proves two "same thing to both sides" inequalities. Which library lemma
does each proof use, and what does that lemma ask for besides `a ≤ b`? Then two more: a factor
`x ^ 2` with no fact about `x`, and a strict hypothesis `a < b` for a goal with `≤`. Last, the
`#check` cards of the lemmas and of `sq_nonneg`.
-/
namespace GcongrBuildsATerm

theorem scale (a b c : ℝ) (h : a ≤ b) (hc : 0 ≤ c) : a * c ≤ b * c := by
  gcongr

/--
info: theorem GcongrBuildsATerm.scale : ∀ (a b c : ℝ), a ≤ b → 0 ≤ c → a * c ≤ b * c :=
fun a b c h hc => mul_le_mul_of_nonneg_right h hc
-/
#guard_msgs in
#print scale

theorem square (x y : ℝ) (hx : 0 ≤ x) (h : x ≤ y) : x ^ 2 ≤ y ^ 2 := by
  gcongr

/--
info: theorem GcongrBuildsATerm.square : ∀ (x y : ℝ), 0 ≤ x → x ≤ y → x ^ 2 ≤ y ^ 2 :=
fun x y hx h => pow_le_pow_left₀ hx h 2
-/
#guard_msgs in
#print square

theorem scale_by_square (a b x : ℝ) (h : a ≤ b) : a * x ^ 2 ≤ b * x ^ 2 := by
  gcongr

theorem strict_closes (a b c : ℝ) (h : a < b) (hc : 0 ≤ c) : a * c ≤ b * c := by
  gcongr

/--
info: mul_le_mul_of_nonneg_right.{u_1} {α : Type u_1} [Mul α] [Zero α] [Preorder α] {a b c : α}
  [MulPosMono α] (hbc : b ≤ c) (ha : 0 ≤ a) : b * a ≤ c * a
-/
#guard_msgs (whitespace := lax) in
#check mul_le_mul_of_nonneg_right

/--
info: pow_le_pow_left₀.{u_2} {M₀ : Type u_2} [MonoidWithZero M₀] [Preorder M₀] {a b : M₀}
  [PosMulMono M₀] [MulPosMono M₀] (ha : 0 ≤ a) (hab : a ≤ b) (n : ℕ) : a ^ n ≤ b ^ n
-/
#guard_msgs (whitespace := lax) in
#check pow_le_pow_left₀

/--
info: sq_nonneg.{u} {R : Type u} [Semiring R] [LinearOrder R] [ExistsAddOfLE R] [PosMulMono R]
  [AddLeftMono R] (a : R) : 0 ≤ a ^ 2
-/
#guard_msgs (whitespace := lax) in
#check sq_nonneg

end GcongrBuildsATerm
