-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ExfalsoOnNotForall
`P` is any property of numbers. If not every number has `P`, then some number lacks it. This
attempt switches the goal to `False` first and then tries to use the hypothesis. The proof stops
at `sorry`. Read the step list: after which step could no tactic finish the proof?
-/
namespace ExfalsoOnNotForall

theorem some_lacks (P : Nat → Prop) (h : ¬ ∀ n, P n) : ∃ n, ¬ P n := by
  exfalso -- @at s1 -- @choice
  apply h -- @at s2 -- @choice
  intro n -- @at s3 -- @safe
  sorry

end ExfalsoOnNotForall
