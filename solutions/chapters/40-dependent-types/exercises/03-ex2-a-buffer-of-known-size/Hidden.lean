-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). 40-03-ex2 lets the learner write `ReadsNewest`. The kill refutes a
-- statement every reader satisfies; this check applies the learner's statement, through
-- `last_snoc`, at every batch and reading, so a narrower or weaker statement fails here. Either
-- orientation is accepted, with the length implicit or explicit.
namespace NewestReading.Hidden
open NewestReading

/-- Hidden check: the learner's `ReadsNewest`, through `last_snoc`, for every batch. -/
-- @lesson 40-03
theorem use_last_snoc {n : Nat} (xs : Vec Nat n) (a : Nat) : (xs.snoc a).last = a := by
  have H : ReadsNewest Vec.last := last_snoc
  unfold ReadsNewest at H
  first
  | exact H xs a
  | exact (H xs a).symm
  | exact H n xs a
  | exact (H n xs a).symm
  | exact H a xs
  | exact (H a xs).symm
  | fail "your statement `ReadsNewest` must say, for every batch `xs` and reading `a`, that `l (xs.snoc a) = a`"

end NewestReading.Hidden
