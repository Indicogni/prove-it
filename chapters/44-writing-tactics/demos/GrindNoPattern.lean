-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GrindNoPattern
`GrindPattern` without its `grind_pattern` line. `size_le` is in the file, proved. Does `grind`
find it on its own?
-/
namespace GrindNoPattern

/-- How many items a stack holds. -/
def size (xs : List Nat) : Nat := xs.length

/-- Pushing an item never makes a stack smaller. -/
theorem size_le (x : Nat) (xs : List Nat) : size xs ≤ size (x :: xs) := by
  unfold size
  simp

theorem four_le (a : Nat) (xs : List Nat) (h : 4 ≤ size xs) : 4 ≤ size (a :: xs) := by
  grind

end GrindNoPattern
