-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace ClampTactic.Hidden

-- @lesson 43-03
/-- Clamping the upper bound itself gives it back. -/
theorem clamp_self (lo hi : Int) (h : lo ≤ hi) : clamp lo hi hi = hi := by
  clamp_cases

-- @lesson 43-03
/-- A value between the bounds is left alone. -/
theorem clamp_of_mem (lo hi x : Int) (h1 : lo ≤ x) (h2 : x ≤ hi) : clamp lo hi x = x := by
  clamp_cases

-- @lesson 43-03
/-- Clamping twice is clamping once. -/
theorem clamp_clamp (lo hi x : Int) (h : lo ≤ hi) :
    clamp lo hi (clamp lo hi x) = clamp lo hi x := by
  clamp_cases

-- @lesson 43-03
/-- A result equal to `lo`, with room between the bounds, means `x` was at most `lo`. -/
theorem le_of_clamp_eq_lo (lo hi x : Int) (h : lo < hi) (hc : clamp lo hi x = lo) : x ≤ lo := by
  clamp_cases

end ClampTactic.Hidden
