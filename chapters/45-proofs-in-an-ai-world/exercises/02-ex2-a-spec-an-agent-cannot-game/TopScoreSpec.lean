-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TopScoreSpec
Core (code) for lesson 45-02. `best` is the top score of the scoreboard. You write `spec`, the
statement a team would hand to an agent before the agent writes `best`, and prove it for `best`.
The check then decides your statement on wrong top scores an agent might return: it must be false
for each of them. The file says nothing about boards of scores other than natural numbers.
-/
namespace TopScoreSpec

/-- The sum of all scores on the board. -/
def total : List Nat → Nat
  | [] => 0
  | x :: xs => x + total xs

/-- The top score on the board: the largest score, 0 for an empty board. -/
def best : List Nat → Nat
  | [] => 0
  | x :: xs => if best xs ≤ x then x else best xs

/-- A few boards to try a statement on with `./prove mutate`. The check uses its own list. -/
def inputs : List (List Nat) := [[], [0], [5], [3, 7, 5], [7, 7], [2, 9, 4, 9]]

-- >>> GAP s1 (core): for every board xs, f xs is the top score of xs.
def spec (f : List Nat → Nat) : Prop :=
  sorry -- GAP
-- <<< GAP s1

-- >>> GAP g1 (core): best meets your statement.
theorem spec_ref : spec best := by
  sorry -- GAP
-- <<< GAP g1

end TopScoreSpec
