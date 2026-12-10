-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- A teammate's rule for `out_of_range`, added after yours, so it is tried first: it closes a goal
-- whose value is its own range's upper end, and fails on every other goal, so each of those
-- falls back to your rules.
macro_rules
  | `(tactic| out_of_range) => `(tactic| (intro h; exact Int.lt_irrefl _ h.2))

namespace InRange.Hidden

-- @lesson 43-02
/-- The notation's level: `x + 1 ∈ᵢ [1, n + 1)` must read as `(x + 1) ∈ᵢ [1, n + 1)`. -/
theorem succ_in (x n : Int) (h0 : 0 ≤ x) (h1 : x < n) : x + 1 ∈ᵢ [1, n + 1) := by
  in_range

-- @lesson 43-02
/-- The notation's level: `a - 1 ∈ᵢ [lo, hi)` must read as `(a - 1) ∈ᵢ [lo, hi)`. -/
theorem pred_in (a lo hi : Int) (h0 : lo < a) (h1 : a ≤ hi) : a - 1 ∈ᵢ [lo, hi) := by
  in_range

-- @lesson 43-02
/-- The notation's level: a conjunction of two memberships. -/
theorem both_in (x y : Int) (hx0 : 0 ≤ x) (hx1 : x < 5) (hy0 : 0 ≤ y) (hy1 : y < 5) :
    x ∈ᵢ [0, 5) ∧ y ∈ᵢ [0, 5) := by
  constructor <;> in_range

-- @lesson 43-02
/-- The notation's level: `¬` applied to a membership. -/
theorem hi_not_in : ¬ 12 ∈ᵢ [-3, 12) := by
  out_of_range

-- @lesson 43-03
/-- `in_range` on numerals the file never mentions. -/
theorem big_in : 1000 ∈ᵢ [-7, 1024) := by
  in_range

-- @lesson 43-03
/-- `in_range` on a goal with free variables. -/
theorem mid_in (lo hi : Int) (h : lo + 2 ≤ hi) : lo + 1 ∈ᵢ [lo, hi) := by
  in_range

-- @lesson 43-03
/-- `out_of_range` on a goal with free variables. -/
theorem below_out (lo hi x : Int) (h : x < lo) : ¬ x ∈ᵢ [lo, hi) := by
  out_of_range

-- @lesson 43-03
/-- `out_of_range` on an empty range. -/
theorem empty_out (n x : Int) : ¬ x ∈ᵢ [n, n) := by
  out_of_range

-- @lesson 43-03
/-- `out_of_range` when the facts come from another membership. -/
theorem apart_out (x : Int) (h : x ∈ᵢ [10, 20)) : ¬ x ∈ᵢ [-5, 10) := by
  out_of_range

-- @lesson 43-03
/-- The teammate's rule at work: a value is never in the range that ends at it. -/
theorem teammate_upper (lo x : Int) : ¬ x ∈ᵢ [lo, x) := by
  out_of_range

-- @lesson 43-03
/-- After the teammate's rule, your rules still serve the shapes it does not cover. -/
theorem teammate_fallback (x : Int) (h : x ∈ᵢ [0, 5)) : ¬ x ∈ᵢ [5, 10) := by
  out_of_range

-- @lesson 43-05
/-- `shift_in` applies: its hypothesis can be met. -/
theorem shift_in_witness : InRange 1 6 4 :=
  shift_in 3 5 (by unfold InRange; decide)

-- @lesson 43-05
/-- `lo_le_of_in` applies: its hypothesis can be met. -/
theorem lo_le_of_in_witness : (2 : Int) ≤ 5 :=
  lo_le_of_in 2 9 5 (by unfold InRange; decide)

-- @lesson 43-05
/-- `not_in_next` applies: its hypothesis can be met. -/
theorem not_in_next_witness : ¬ InRange 5 10 3 :=
  not_in_next 3 (by unfold InRange; decide)

end InRange.Hidden
