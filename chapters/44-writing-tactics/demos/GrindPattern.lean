-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GrindPattern
`grind` uses a lemma when a term of the right shape appears: the lemma's pattern. `size_le` says
a stack never shrinks when an item is pushed. Before the `grind_pattern` line, `grind` cannot
prove `four_le`; after it, can it? Which term in the goal matches the pattern?
-/
namespace GrindPattern

/-- How many items a stack holds. -/
def size (xs : List Nat) : Nat := xs.length

/-- Pushing an item never makes a stack smaller. -/
theorem size_le (x : Nat) (xs : List Nat) : size xs ≤ size (x :: xs) := by
  unfold size
  simp

-- `grind` may use `size_le` wherever a term `size (x :: xs)` appears.
grind_pattern size_le => size (x :: xs)

theorem four_le (a : Nat) (xs : List Nat) (h : 4 ≤ size xs) : 4 ≤ size (a :: xs) := by
  grind

end GrindPattern
