-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# EuclidTrace
Euclid's algorithm, keeping every pair it visits. Which pairs does it visit from `(252, 198)`,
and how many? Then the same walk from `(29464, 5)`, the numbers behind lesson 33-05's toy key.
-/
namespace EuclidTrace

/-- Every pair `(a, b)` that Euclid's algorithm visits, ending with the pair whose `b` is `0`. -/
def euclidTrace (a b : ℕ) : List (ℕ × ℕ) :=
  if b = 0 then [(a, b)] else (a, b) :: euclidTrace b (a % b)
termination_by b
decreasing_by exact Nat.mod_lt a (by omega)

/-- info: [(252, 198), (198, 54), (54, 36), (36, 18), (18, 0)] -/
#guard_msgs in
#eval euclidTrace 252 198

#eval (euclidTrace 252 198).length -- @at steps

/-- info: [(29464, 5), (5, 4), (4, 1), (1, 0)] -/
#guard_msgs in
#eval euclidTrace 29464 5

end EuclidTrace
