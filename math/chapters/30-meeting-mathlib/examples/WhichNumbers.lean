-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# WhichNumbers
Lesson 30-04: the two-squares inequality, `2 * a * b ≤ a ^ 2 + b ^ 2`, stated over six types of
numbers. The lemma `two_mul_le_add_sq` is stated once, for every type `R` that answers its
square-bracket arguments. For which of these six types does Lean accept the same line? Each goal
is an `example`, so a search tactic run there finds only the library.
-/
namespace WhichNumbers

/-- The two-squares inequality over the real numbers `ℝ`. -/
example (a b : ℝ) : 2 * a * b ≤ a ^ 2 + b ^ 2 := by
  exact two_mul_le_add_sq a b -- @at r

/-- The two-squares inequality over the rational numbers `ℚ`, the fractions. -/
example (a b : ℚ) : 2 * a * b ≤ a ^ 2 + b ^ 2 := by
  exact two_mul_le_add_sq a b -- @at q

/-- The two-squares inequality over the integers `ℤ`. -/
example (a b : ℤ) : 2 * a * b ≤ a ^ 2 + b ^ 2 := by
  exact two_mul_le_add_sq a b -- @at z

/-- The two-squares inequality over the natural numbers `ℕ`, which have no negatives. -/
example (a b : ℕ) : 2 * a * b ≤ a ^ 2 + b ^ 2 := by
  exact two_mul_le_add_sq a b -- @at n

/-- The two-squares inequality over bytes, `UInt8`: the numbers 0 to 255, where `+`, `*` and
`^` wrap around past 255. -/
example (a b : UInt8) : 2 * a * b ≤ a ^ 2 + b ^ 2 := by
  exact two_mul_le_add_sq a b -- @at b

/-- The two-squares inequality over `Fin 5`: the numbers 0 to 4, where `+`, `*` and `^` wrap
around past 4 (arithmetic modulo 5). -/
example (a b : Fin 5) : 2 * a * b ≤ a ^ 2 + b ^ 2 := by
  exact two_mul_le_add_sq a b -- @at f

end WhichNumbers
