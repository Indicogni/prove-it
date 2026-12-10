-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GrindTooSpecific
`GrindPattern` with a narrower pattern: `size (x :: xs) ≤ 4` instead of `size (x :: xs)`. Lean
accepts it, since it mentions both variables. Does `grind` now prove `four_le`? Read the
e-matching section of its report: which pattern does `grind` hold for `size_le`, and did it fire?
-/
namespace GrindTooSpecific

/-- How many items a stack holds. -/
def size (xs : List Nat) : Nat := xs.length

/-- Pushing an item never makes a stack smaller. -/
theorem size_le (x : Nat) (xs : List Nat) : size xs ≤ size (x :: xs) := by
  unfold size
  simp

-- A pattern that names a whole inequality, with the number 4 in it.
grind_pattern size_le => size (x :: xs) ≤ 4

theorem four_le (a : Nat) (xs : List Nat) (h : 4 ≤ size xs) : 4 ≤ size (a :: xs) := by
  grind

end GrindTooSpecific
