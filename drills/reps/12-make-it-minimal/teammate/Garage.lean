-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Garage
A teammate's file (rep 12 reads it; nothing here is yours to edit). A car park keeps a counter of
its spaces and of the spaces taken, lets cars in and out, and reports what is free. The last proof
fails.
-/
namespace Garage

/-- A car park's counter. -/
structure Garage where
  spaces : Nat
  taken : Nat

/-- The spaces still free. -/
def free (g : Garage) : Nat :=
  g.spaces - g.taken

/-- `n` cars drive in. -/
def enter (n : Nat) (g : Garage) : Garage :=
  { g with taken := g.taken + n }

/-- `n` cars drive out (never more than are in). -/
def leave (n : Nat) (g : Garage) : Garage :=
  { g with taken := g.taken - n }

/-- A whole day's traffic: each entry is cars in, then cars out. -/
def replay (day : List (Nat × Nat)) (g : Garage) : Garage :=
  match day with
  | [] => g
  | (i, o) :: rest => replay rest (leave o (enter i g))

/-- Leaving never takes more spaces. -/
theorem leave_taken_le (n : Nat) (g : Garage) : (leave n g).taken ≤ g.taken := by
  simp only [leave]
  omega

/-- An empty day changes nothing. -/
theorem replay_nil (g : Garage) : replay [] g = g := rfl

/-- Entering never changes the number of spaces. -/
theorem enter_spaces (n : Nat) (g : Garage) : (enter n g).spaces = g.spaces := rfl

/-- Cars that fit in the free spaces can all enter without overfilling the car park. -/
theorem enter_fits (g : Garage) (n : Nat) (h : n ≤ free g) : (enter n g).taken ≤ g.spaces := by
  simp only [enter]
  omega

end Garage
