-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# KindsToName
Read-the-state item 11-01-st: four proof attempts, each stopped at an `omega` that cannot close
its goal. For each, read the state at the step that fails and ask the questions of lesson 11-01
in order: is the theorem false? If so, is the code or the statement at fault? If not, is what
the proof carries too weak, or is a lemma missing?
-/
namespace KindsToName

/-- Attempt 1: joining a second list never makes the first one shorter. -/
theorem length_le_append (xs ys : List Nat) : xs.length ≤ (xs ++ ys).length := by
  omega -- @at p1

/-- The number of tiles that cover a floor `w` tiles wide and `d` tiles deep. -/
def tiles (w d : Nat) : Nat := w * d + w

/-- Attempt 2: a floor twice as deep needs twice the tiles. -/
theorem tiles_double_depth (w d : Nat) : tiles w (2 * d) = 2 * tiles w d := by
  unfold tiles -- @at q1
  omega -- @at q2

/-- A switch whose reading alternates: 0 at the start, then 3, then 0, then 3, … -/
def reading : Nat → Nat
  | 0 => 0
  | n + 1 => 3 - reading n

/-- Attempt 3: the switch never reads 1. -/
theorem reading_ne_one (n : Nat) : reading n ≠ 1 := by
  induction n with -- @at r1
  | zero => decide -- @at r2
  | succ k ih =>
    show 3 - reading k ≠ 1 -- @at r3
    omega -- @at r4

/-- Half of `n`, rounded down: how many full pairs `n` items make. -/
def half (n : Nat) : Nat := n / 2

/-- Attempt 4: two halves make the whole. -/
theorem half_add_half (n : Nat) : half n + half n = n := by
  unfold half -- @at s1
  omega -- @at s2

end KindsToName
