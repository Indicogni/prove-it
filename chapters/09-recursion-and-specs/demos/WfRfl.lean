-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WfRfl
A test written as a theorem. `gcdSub` is the subtraction gcd of `WfIrreducible.lean`, accepted
by Lean with the measure `a + b`, and `#guard gcdSub 12 18 == 6` passes. The theorem below states
the same fact and closes it with `rfl`. Where does Lean stop, and what does the message say it
expected?
-/
namespace WfRfl

/-- Subtract the smaller number from the larger until one of them is 0. -/
def gcdSub (a b : Nat) : Nat :=
  if a = 0 then b
  else if b = 0 then a
  else if a < b then gcdSub a (b - a)
  else gcdSub (a - b) b
termination_by a + b
decreasing_by all_goals omega

#guard gcdSub 12 18 == 6

theorem gcdSub_12_18 : gcdSub 12 18 = 6 := rfl

end WfRfl
