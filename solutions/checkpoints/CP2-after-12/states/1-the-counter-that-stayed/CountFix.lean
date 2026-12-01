-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CountFix
Checkpoint 2, states task 1. `attempt/CountAttempt.lean` tries this statement and gets stuck in one
branch. Here you prove the same statement. It says nothing about how fast the loop runs.
-/
namespace CountFix

/-- The number of readings above 100, one call per reading. -/
def countAbove (xs : List Nat) : Nat :=
  match xs with
  | [] => 0
  | x :: rest => if 100 < x then countAbove rest + 1 else countAbove rest

/-- The same count as a loop: `n` is the count so far. -/
def countGo (n : Nat) (xs : List Nat) : Nat :=
  match xs with
  | [] => n
  | x :: rest => if 100 < x then countGo (n + 1) rest else countGo n rest

/-- From any starting count, the loop ends at that count plus the readings above 100. -/
theorem countGo_eq (n : Nat) (xs : List Nat) : countGo n xs = n + countAbove xs := by
  -- >>> GAP g1 (read-state): prove the statement for every starting count
  induction xs generalizing n with
  | nil =>
    rfl
  | cons x rest ih =>
    unfold countGo countAbove
    by_cases hx : 100 < x
    · simp [hx]
      rw [ih (n + 1)]
      omega
    · simp [hx]
      exact ih n
  -- <<< GAP g1

end CountFix
