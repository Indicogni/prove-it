-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
import Mathlib
/-!
# NumeralsDefault
Lesson 30-04 (`:::deeper` only): the two `#check` lines of `RealInstances` print the same text.
With the type of every numeral printed, which number type did Lean choose for `R` in each?
Read-only: `pp.numericTypes` is taught in 31-01.
-/
namespace NumeralsDefault

/--
info: two_mul_le_add_sq (3 : ℕ) (4 : ℕ) : (2 : ℕ) * (3 : ℕ) * (4 : ℕ) ≤ (3 : ℕ) ^ (2 : ℕ) + (4 : ℕ) ^ (2 : ℕ)
-/
#guard_msgs (whitespace := lax) in
set_option pp.numericTypes true in
#check two_mul_le_add_sq 3 4

/--
info: two_mul_le_add_sq (3 : ℝ) (4 : ℝ) : (2 : ℝ) * (3 : ℝ) * (4 : ℝ) ≤ (3 : ℝ) ^ (2 : ℕ) + (4 : ℝ) ^ (2 : ℕ)
-/
#guard_msgs (whitespace := lax) in
set_option pp.numericTypes true in
#check two_mul_le_add_sq (R := ℝ) 3 4

end NumeralsDefault
