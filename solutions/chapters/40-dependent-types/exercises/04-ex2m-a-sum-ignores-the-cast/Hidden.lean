-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). 40-04-ex2m lets the learner write `EmptyKeepsSum app`. The kill
-- refutes a statement every append satisfies; this check derives the sum equation for every vector
-- from the learner's statement, so a narrower or weaker statement fails here. Either orientation is
-- accepted, with the length implicit or explicit.
namespace SumIgnoresCast.Hidden
open SumIgnoresCast

/-- Hidden check: the learner's `EmptyKeepsSum`, through `sum_append_nil`, for every vector. -/
-- @lesson 40-04
theorem use_sum_append_nil {n : Nat} (xs : Vec Nat n) : (xs.append Vec.nil).sum = xs.sum := by
  have H : EmptyKeepsSum Vec.append := sum_append_nil
  unfold EmptyKeepsSum at H
  first
  | exact H xs
  | exact (H xs).symm
  | exact H n xs
  | exact (H n xs).symm
  | fail "your statement `EmptyKeepsSum` must say, for every vector `xs`, that `(app xs Vec.nil).sum = xs.sum`"

end SumIgnoresCast.Hidden
