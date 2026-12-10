-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). 40-05-ex2m lets the learner write `ScalesSum`. The kill refutes a
-- statement every scaling satisfies; this check applies the learner's statement, through
-- `sumL_scaleL`, at every factor and list, so a narrower or weaker statement fails here. Either
-- order of the product and either orientation is accepted.
namespace ScaleTwoWays.Hidden
open ScaleTwoWays

/-- Hidden check: the learner's `ScalesSum`, through `sumL_scaleL`, everywhere. -/
-- @lesson 40-05
theorem use_sumL_scaleL (c : Nat) (xs : List Nat) : sumL (scaleL c xs) = c * sumL xs := by
  have H : ScalesSum scaleL := sumL_scaleL
  unfold ScalesSum at H
  first
  | exact H c xs
  | exact (H c xs).symm
  | exact (H c xs).trans (Nat.mul_comm _ _)
  | exact ((H c xs).trans (Nat.mul_comm _ _)).symm
  | exact (H c xs).symm.trans (Nat.mul_comm _ _)
  | exact H xs c
  | exact (H xs c).trans (Nat.mul_comm _ _)
  | fail "your statement `ScalesSum` must say, for every factor `c` and list `xs`, that `sumL (sc c xs) = c * sumL xs`"

end ScaleTwoWays.Hidden
