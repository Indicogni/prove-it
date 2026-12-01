-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CountAttempt
A teammate's attempt, for checkpoint 2. `countGo n xs` counts the readings of `xs` above 100,
starting from the count `n`. The statement says it ends at `n` plus the count `countAbove xs`.
The teammate stopped at the `sorry`. Read the state after each line: which line decided what the
hypothesis `ih` can talk about?
-/
namespace CountAttempt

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

theorem countGo_eq (n : Nat) (xs : List Nat) : countGo n xs = n + countAbove xs := by
  induction xs with
  | nil =>
    rfl
  | cons x rest ih =>
    unfold countGo countAbove
    by_cases hx : 100 < x
    · simp [hx]
      sorry
    · simp [hx]
      exact ih

end CountAttempt
