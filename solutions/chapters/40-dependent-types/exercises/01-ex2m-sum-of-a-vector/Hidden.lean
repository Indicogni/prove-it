-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). 40-01-ex2m lets the learner write `AddsOverJoins`. The kill refutes
-- a statement every function satisfies; this check applies the learner's statement, through
-- `sum_append`, at every pair of vectors, so a narrower or weaker statement fails here. Either
-- order of the two sums is accepted, with the lengths implicit or explicit.
namespace SumOfAVector.Hidden
open SumOfAVector

/-- Hidden check: the learner's `AddsOverJoins`, through `sum_append`, for every pair of vectors. -/
-- @lesson 40-01
theorem use_sum_append {n m : Nat} (xs : Vec Nat n) (ys : Vec Nat m) :
    (xs.append ys).sum = xs.sum + ys.sum := by
  have H : AddsOverJoins Vec.sum := sum_append
  unfold AddsOverJoins at H
  first
  | (have h1 := @H _ _ xs ys; omega)
  | (have h1 := @H _ _ ys xs; omega)
  | fail "your statement `AddsOverJoins` must say, for every two vectors `xs` and `ys`, that `s (xs.append ys) = s xs + s ys`"

end SumOfAVector.Hidden
