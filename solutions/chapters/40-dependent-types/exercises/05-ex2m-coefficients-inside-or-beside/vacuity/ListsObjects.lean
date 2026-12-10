-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (AUTHORING §7.10): with `ScalesSum sc` replaced by a list of the reference objects
-- (`sc = scaleL ∨ sc = truncL`), the statement no longer follows from its meaning. Collapsing a list to the one coefficient `c * sumL xs`
-- multiplies the value at 1 by `c` too, yet it is not `scaleL`. The hidden check
-- `use_sumL_scaleL` refuses this variant in grading too.
theorem ScaleTwoWays.refute_lists_meaning :
    ¬ ((∀ (c : Nat) (xs : List Nat),
          ScaleTwoWays.sumL [c * ScaleTwoWays.sumL xs] = c * ScaleTwoWays.sumL xs) →
        ScaleTwoWays.ScalesSum (fun c xs => [c * ScaleTwoWays.sumL xs])) := by
  intro h
  have H := h (fun c xs => by simp [ScaleTwoWays.sumL])
  unfold ScaleTwoWays.ScalesSum at H
  first
  | (have e := congrFun (congrFun H 1) [1, 2]; revert e; decide)
  | (rcases H with e | e <;> (have e2 := congrFun (congrFun e 1) [1, 2]; revert e2; decide))
