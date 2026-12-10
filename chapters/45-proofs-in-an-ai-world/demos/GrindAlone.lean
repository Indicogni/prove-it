-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GrindAlone
`grind`, on its own, on a goal from the scoreboard: every score is at most the total. It ships
with Lean and runs on your machine. Does it close the goal, and if not, what does it report?
-/
namespace GrindAlone

/-- The sum of all scores on the board. -/
def total : List Nat → Nat
  | [] => 0
  | x :: xs => x + total xs

/-- Every score is at most the total. -/
theorem le_total (xs : List Nat) (x : Nat) (h : x ∈ xs) : x ≤ total xs := by
  grind

end GrindAlone
