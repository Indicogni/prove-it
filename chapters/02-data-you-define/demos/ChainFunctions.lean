-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ChainFunctions
Two ways to chain functions: `∘` (read "composed with", typed `\comp`) and `|>` (read "then",
"pipe into"). Is `(double ∘ addOne) 3` the same as `3 |> double |> addOne`? Which function runs
first in each?
-/
namespace ChainFunctions

/-- Twice `n`. -/
def double (n : Nat) : Nat := n + n

/-- One more than `n`. -/
def addOne (n : Nat) : Nat := n + 1

/-- info: 8 -/
#guard_msgs in
#eval (double ∘ addOne) 3

/-- info: 7 -/
#guard_msgs in
#eval (addOne ∘ double) 3

/-- info: 8 -/
#guard_msgs in
#eval 3 |> addOne |> double

/-- info: 7 -/
#guard_msgs in
#eval 3 |> double |> addOne

/-- info: [4, 6, 8] -/
#guard_msgs in
#eval [1, 2, 3].map (double ∘ addOne)

#eval (double ∘ addOne) 3 -- @at composed
#eval 3 |> double |> addOne -- @at piped

end ChainFunctions
