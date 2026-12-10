-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace MulAc.Hidden

-- @lesson 44-04
/-- Two factors swapped. -/
theorem swap_two (x y : Nat) : x * y = y * x := by
  mul_ac

-- @lesson 44-04
/-- Four factors, grouped in pairs on one side and nested on the other. -/
theorem four_factors (a b c d : Nat) : (a * b) * (c * d) = d * (c * (b * a)) := by
  mul_ac

-- @lesson 44-04
/-- A repeated factor: the normal form keeps both copies. -/
theorem repeated_factor (a b : Nat) : a * (a * b) = b * (a * a) := by
  mul_ac

-- @lesson 44-04
/-- Factors that are applications, not variables. -/
theorem app_factors (f : Nat → Nat) (x y : Nat) : f x * (y * f y) = f y * (f x * y) := by
  mul_ac

-- @lesson 44-04
/-- Six factors, reversed. -/
theorem six_reversed (a b c d e g : Nat) :
    a * (b * (c * (d * (e * g)))) = g * (e * (d * (c * (b * a)))) := by
  mul_ac

-- @lesson 44-04
/-- Factors that `intro` put into the context immediately before the tactic runs. -/
theorem after_intro : ∀ m n : Nat, m * (n * m) = (m * m) * n := by
  intro m n
  mul_ac

-- @lesson 44-04
/-- Two products of different factors: the tactic must refuse on its own line. -/
theorem refuses_different_factors (a b c : Nat) (h : a * b = a * c) : a * b = a * c := by
  fail_if_success mul_ac
  exact h

-- @lesson 44-04
/-- A goal that is not an equation. -/
theorem refuses_not_eq (a b : Nat) (h : a * b ≤ b * a) : a * b ≤ b * a := by
  fail_if_success mul_ac
  exact h

-- @lesson 44-04
/-- An equation between integers: one atom on both sides, but the proof `sound` builds is about
natural numbers, so its type is not the goal and the tactic must refuse before it assigns. -/
theorem refuses_int (x : Int) : x = x := by
  fail_if_success mul_ac
  rfl

end MulAc.Hidden
