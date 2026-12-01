-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LoopTraces
The calls of the two accumulator loops of lesson 08-04, evaluated one by one. Each call returns the
same result as the call before it, with a smaller first argument and a new accumulator.
-/
namespace LoopTraces

/-- The same sum as a loop: add `n`, then `n - 1`, … into the accumulator `acc`. -/
def sumLoop : Nat → Nat → Nat
  | 0, acc => acc
  | n + 1, acc => sumLoop n (acc + (n + 1))

/-- Reverse with an accumulator: move each element onto the front of `acc`. -/
def revAcc {α : Type} : List α → List α → List α
  | [], acc => acc
  | x :: rest, acc => revAcc rest (x :: acc)

/-- info: [6, 6, 6, 6] -/
#guard_msgs in
#eval [sumLoop 3 0, sumLoop 2 3, sumLoop 1 5, sumLoop 0 6]

/-- info: [[3, 2, 1], [3, 2, 1], [3, 2, 1], [3, 2, 1]] -/
#guard_msgs in
#eval [revAcc [1, 2, 3] [], revAcc [2, 3] [1], revAcc [3] [2, 1], revAcc [] [3, 2, 1]]

end LoopTraces
