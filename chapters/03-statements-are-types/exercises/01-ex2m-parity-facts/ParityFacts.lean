-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ParityFacts
Core exercise for lesson 03-01, math variant. Three claims about fixed values about whole numbers: an
equation about the parity check `isEven`, an inequality, and a claim that is false, shown false
through its `Bool` form. Read each statement aloud before you prove it.
-/
namespace ParityFacts

/-- `isEven n` computes whether `n` is even: the answer is `true` or `false`. -/
def isEven : Nat → Bool
  | 0 => true
  | 1 => false
  | n + 2 => isEven n

/-- 100 is even, as the check computes it. -/
theorem even_hundred : isEven 100 = true := by
  -- >>> GAP g1 (core): the check computes to true at 100; prove the equation in one step.
  sorry -- GAP
  -- <<< GAP g1

/-- Seven thirteens are at most a hundred. -/
theorem thirteen_sevens_le : 7 * 13 ≤ 100 := by
  -- >>> GAP g2 (core): an inequality, not an equation; prove it in one step.
  sorry -- GAP
  -- <<< GAP g2

/-- The claim "91 is a multiple of 3" is false: its decision procedure returns `false`. -/
theorem ninety_one_not_mult_three : decide (91 % 3 = 0) = false := by
  -- >>> GAP g3 (core): show the claim false through its Bool form, in one step.
  sorry -- GAP
  -- <<< GAP g3

end ParityFacts
