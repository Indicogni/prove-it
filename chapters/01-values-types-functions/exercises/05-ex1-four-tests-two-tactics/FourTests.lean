-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FourTests
Warm-up for lesson 01-05: four tests of three supplied functions, each written as a theorem. Each
proof is one step after `by`: `rfl` or `decide`. Use `rfl` on every equation, and `decide` where
`rfl` does not work.
-/
namespace FourTests

/-- `double n` is `n + n`. -/
def double (n : Nat) : Nat := n + n

/-- `sumTo n` is 0 + 1 + … + n. Chapter 02 teaches this way of writing a definition: one line
for 0, and one line for each number after it, which uses the line before. -/
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n

/-- The average of two natural numbers, rounded down. -/
def average (a b : Nat) : Nat := (a + b) / 2

/-- A test of `double` at the input 21. -/
theorem double_21 : double 21 = 42 := by
  -- >>> GAP g1 (warm-up): one step that proves this equation
  sorry -- GAP
  -- <<< GAP g1

/-- A test of `sumTo` at the input 4. -/
theorem sumTo_4 : sumTo 4 = 10 := by
  -- >>> GAP g2 (warm-up): one step that proves this equation
  sorry -- GAP
  -- <<< GAP g2

/-- A test that is not an equation: 10 is less than `sumTo 5`. -/
theorem ten_lt : 10 < sumTo 5 := by
  -- >>> GAP g3 (warm-up): one step that proves this comparison
  sorry -- GAP
  -- <<< GAP g3

/-- A test of `average` at the inputs 4 and 7. -/
theorem average_4_7 : average 4 7 = 5 := by
  -- >>> GAP g4 (warm-up): one step that proves this equation
  sorry -- GAP
  -- <<< GAP g4

end FourTests
