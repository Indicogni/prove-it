-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MidpointCheck
Lesson 00-03 practice: four everyday claims about the midpoint of two integers. Which one
fails, and for which input? You answer with three values: a claim number and one input. You
write no proof; the course evaluates the claim at your input.
-/
namespace MidpointCheck

/-- The midpoint of `lo` and `hi`, rounded down (floor) to an integer. -/
def midpoint (lo hi : Int) : Int := (lo + hi) / 2

/-- Does claim k hold at the input lo, hi? true or false, for this one input. -/
def holdsAt (k : Nat) (lo hi : Int) : Bool :=
  match k with
  | 1 => decide (lo ≤ hi → lo ≤ midpoint lo hi)
  | 2 => decide (lo ≤ hi → midpoint lo hi ≤ hi)
  | 3 => decide (lo < hi → midpoint lo hi < hi)
  | 4 => decide (lo < hi → lo < midpoint lo hi)
  | _ => true

-- To try a claim at one input in the browser version, add a line such as
--   #eval holdsAt 1 2 5
-- directly above `end MidpointCheck` and read the answer beside it. In your own copy of this
-- file, change only the three GAP regions.

/-- Which claim, 1 to 4, is false for some input? -/
def failingClaim : Nat :=
  -- >>> GAP g1 (core): the number of the claim that fails, 1 to 4
  sorry -- GAP
  -- <<< GAP g1

/-- The first number of an input where that claim fails. -/
def lo : Int :=
  -- >>> GAP g2 (core): lo, an integer from 0 up, that makes the claim fail
  sorry -- GAP
  -- <<< GAP g2

/-- The second number of the same input. -/
def hi : Int :=
  -- >>> GAP g3 (core): hi, an integer from 0 up, that makes the claim fail
  sorry -- GAP
  -- <<< GAP g3

end MidpointCheck
