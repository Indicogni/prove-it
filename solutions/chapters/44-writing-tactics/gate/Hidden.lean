-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace SumNorm.Hidden

-- @lesson 44-04
/-- Numerals only, three of them. -/
theorem numerals_only : 10 + 20 + 12 = 42 := by
  sum_norm

-- @lesson 44-02
/-- A single atom and a zero. -/
theorem atom_zero (x : Nat) : 0 + x = x + 0 := by
  sum_norm

-- @lesson 44-04
/-- Repeated atoms on both sides. -/
theorem repeated (x y : Nat) : x + y + x + y = y + y + x + x := by
  sum_norm

-- @lesson 44-02
/-- Atoms that are applications; a sum inside an atom stays inside it. -/
theorem applications (g h : Nat → Nat) (x y : Nat) :
    g (x + 1) + h y + 2 = 1 + h y + g (x + 1) + 1 := by
  sum_norm

-- @lesson 44-02
/-- A product is an atom. -/
theorem product_atom (x y : Nat) : x * y + 1 = 1 + x * y := by
  sum_norm

-- @lesson 44-04
/-- Deep nesting on both sides. -/
theorem deep (a b c d : Nat) : a + (b + 1) + (c + 2) + d = d + (c + (b + a)) + 3 := by
  sum_norm

-- @lesson 44-04
/-- Numerals split differently on the two sides. -/
theorem split_numerals (x : Nat) : 3 + x + 4 = x + 7 := by
  sum_norm

-- @lesson 44-04
/-- Eight atoms, reversed. -/
theorem long_sum (a b c d e f g h : Nat) :
    a + b + c + d + e + f + g + h = h + g + f + e + d + c + b + a := by
  sum_norm

-- @lesson 44-03
/-- The goal's variables were introduced by `intro`: they live in the goal's local context. -/
theorem after_intro : ∀ x y : Nat, x + 1 + y = y + x + 1 := by
  intro x y
  sum_norm

-- @lesson 44-03
/-- Two goals, each closed by its own call. -/
theorem two_goals (x : Nat) : x + 1 = 1 + x ∧ 2 + x = x + 1 + 1 :=
  ⟨by sum_norm, by sum_norm⟩

end SumNorm.Hidden
