-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Int.Notation
import Mathlib.Tactic.NormNum

/-!
# NumberSystems
Lesson 31-01: one formula read in two number systems. The midpoint of a binary search in ℕ and
the same formula in ℚ; the half, `7 / 2`, in ℕ and in ℚ; a triangle number, whose division by 2
comes out the same in both. The file proves nothing: each line evaluates one closed expression.
-/
namespace NumberSystems

/-- The midpoint a binary search probes: `lo` plus half the gap. -/
def mid (lo hi : ℕ) : ℕ := lo + (hi - lo) / 2

/-- The same formula over the rational numbers. -/
def midQ (lo hi : ℚ) : ℚ := lo + (hi - lo) / 2

#eval mid 8 3 -- @at n83

#eval midQ 3 8 -- @at q38

#eval midQ 8 3 -- @at q83

#eval (7 / 2 : ℕ) -- @at halfNat

#eval (7 / 2 : ℚ) -- @at halfRat

/-- `1 + 2 + ⋯ + n`, added up one term at a time. -/
def sumTo : ℕ → ℕ
  | 0 => 0
  | n + 1 => sumTo n + (n + 1)

/-- The `n`-th triangle number by the closed formula, divided in ℕ. -/
def triangle (n : ℕ) : ℕ := n * (n + 1) / 2

#eval sumTo 7 -- @at sum7

#eval triangle 7 -- @at tri7

#eval (7 * (7 + 1) / 2 : ℚ) -- @at tri7Rat

end NumberSystems
