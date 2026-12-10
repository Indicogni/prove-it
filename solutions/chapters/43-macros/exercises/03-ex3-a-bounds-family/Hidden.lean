-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace Bounds.Hidden

-- @lesson 43-03
/-- The lower bound of `clamp`. -/
theorem lo_le_clamp (lo hi x : Int) (h : lo ≤ hi) : lo ≤ clamp lo hi x := by
  bounds

-- @lesson 43-03
/-- A value `clamp` leaves alone lies between the bounds (`clamp` in a hypothesis). -/
theorem mem_of_clamp_eq (lo hi x : Int) (hc : clamp lo hi x = x) : lo ≤ x ∧ x ≤ hi := by
  bounds

-- @lesson 43-03
/-- When `b ≤ a`, adding `b` back undoes the subtraction. -/
theorem satSub_add (a b : Nat) (h : b ≤ a) : satSub a b + b = a := by
  bounds

-- @lesson 43-03
/-- A positive result means `b` was below `a` (`satSub` in a hypothesis). -/
theorem lt_of_satSub_pos (a b : Nat) (h : 0 < satSub a b) : b < a := by
  bounds

-- @lesson 43-03
/-- Before the last slot, the next index is one more. -/
theorem nextIndex_of_lt (i n : Nat) (h : i + 1 < n) : nextIndex i n = i + 1 := by
  bounds

-- @lesson 43-03
/-- At the last slot, the next index wraps to the start. -/
theorem nextIndex_last (n : Nat) (h : 0 < n) : nextIndex (n - 1) n = 0 := by
  bounds

end Bounds.Hidden
