-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace IneqTactic.Hidden

-- @lesson 43-03
/-- A chain of two hypotheses, with room to spare. -/
theorem lt_add_one_of_le_of_lt (a b c : ℝ) (h1 : a ≤ b) (h2 : b < c) : a < c + 1 := by
  ineq

-- @lesson 43-03
/-- A sum of two squares is nonnegative. -/
theorem sq_add_sq_nonneg (x : ℝ) : 0 ≤ (x - 1) ^ 2 + x ^ 2 := by
  ineq

-- @lesson 43-03
/-- A product and a quotient of positive numbers, added, stay positive. -/
theorem mul_add_div_pos (a b : ℝ) (ha : 0 < a) (hb : 0 < b) : 0 < a * b + a / b := by
  ineq

-- @lesson 43-03
/-- Between zero and one, squaring makes a number smaller. -/
theorem sq_le_self (a : ℝ) (h1 : 0 ≤ a) (h2 : a ≤ 1) : a ^ 2 ≤ a := by
  ineq

-- @lesson 43-03
/-- Squaring keeps the order of nonnegative numbers. -/
theorem sq_le_sq_of_le (x y : ℝ) (h : 0 ≤ x) (hy : x ≤ y) : x ^ 2 ≤ y ^ 2 := by
  ineq

end IneqTactic.Hidden
