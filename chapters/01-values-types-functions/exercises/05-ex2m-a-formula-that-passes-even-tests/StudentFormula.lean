-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# StudentFormula
Core (math) for lesson 01-05: a student's formula for 0 + 1 + … + n passes two tests. Prove the
two tests, then find an input where the formula is wrong. You write one proof step per test and
one number.
-/
namespace StudentFormula

/-- `sumTo n` is 0 + 1 + … + n. Chapter 02 teaches this way of writing a definition: one line
for 0, and one line for each number after it, which uses the line before. -/
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n

/-- A student split n(n + 1)/2 into n²/2 + n/2, each half rounded down on `Nat`. -/
def studentForm (n : Nat) : Nat := n * n / 2 + n / 2

/-- The formula passes a test at 4. -/
theorem agree_at_4 : sumTo 4 = studentForm 4 := by
  -- >>> GAP g1 (core): one step that proves this equation
  sorry -- GAP
  -- <<< GAP g1

/-- The formula passes a test at 10. -/
theorem agree_at_10 : sumTo 10 = studentForm 10 := by
  -- >>> GAP g2 (core): one step that proves this equation
  sorry -- GAP
  -- <<< GAP g2

/-- An input where `sumTo` and `studentForm` give different values. -/
def disagreeAt : Nat :=
  -- >>> GAP g3 (core): a natural number where the formula is wrong
  sorry -- GAP
  -- <<< GAP g3

end StudentFormula
