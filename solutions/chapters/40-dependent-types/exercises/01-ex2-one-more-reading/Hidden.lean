-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). 40-01-ex2 lets the learner write `AppendsAtEnd`. The kill refutes a
-- statement that every function satisfies; this check applies the learner's statement, through
-- `toList_snoc`, at every batch, so a narrower or weaker statement fails here. Either orientation is
-- accepted, with `n` implicit or explicit.
namespace OneMoreReading.Hidden
open OneMoreReading

/-- Hidden check: the learner's `AppendsAtEnd`, through `toList_snoc`, for every batch. -/
-- @lesson 40-01
theorem use_toList_snoc {n : Nat} (xs : Vec Nat n) (a : Nat) :
    (xs.snoc a).toList = xs.toList ++ [a] := by
  have h : AppendsAtEnd Vec.snoc := toList_snoc
  unfold AppendsAtEnd at h
  first
  | exact h xs a
  | exact (h xs a).symm
  | exact h _ xs a
  | exact (h _ xs a).symm
  | exact h a xs
  | exact (h a xs).symm
  | fail "your statement `AppendsAtEnd` must say, for every batch `xs` and reading `a`, that `(s xs a).toList = xs.toList ++ [a]`"

end OneMoreReading.Hidden
