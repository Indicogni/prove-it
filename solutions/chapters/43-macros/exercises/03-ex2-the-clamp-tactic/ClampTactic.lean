-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ClampTactic
Core (code) for lesson 43-03: a tactic `clamp_cases` that proves facts about chapter 00's clamp,
whether `clamp` appears in the goal or in a hypothesis. The three theorems below are proved by
your tactic alone; the course's hidden checks use it on facts about `clamp` you have not seen.
-/
namespace ClampTactic

/-- The clamp of chapter 00: below `lo` gives `lo`, above `hi` gives `hi`, otherwise `x`. -/
def clamp (lo hi x : Int) : Int := if x < lo then lo else if hi < x then hi else x

-- >>> GAP s1 (core): the tactic `clamp_cases`, for goals about `clamp` in the goal or in a hypothesis.
macro "clamp_cases" : tactic => `(tactic| (simp only [clamp] at *; grind))
-- <<< GAP s1

/-- The upper bound. -/
theorem clamp_le_hi (lo hi x : Int) (h : lo ≤ hi) : clamp lo hi x ≤ hi := by
  -- >>> GAP g1 (core): one step, your tactic.
  clamp_cases
  -- <<< GAP g1

/-- The lower bound. -/
theorem lo_le_clamp (lo hi x : Int) (h : lo ≤ hi) : lo ≤ clamp lo hi x := by
  -- >>> GAP g2 (core): one step, your tactic.
  clamp_cases
  -- <<< GAP g2

/-- A value that `clamp` leaves alone lies between the bounds. -/
theorem mem_of_clamp_eq (lo hi x : Int) (hc : clamp lo hi x = x) : lo ≤ x ∧ x ≤ hi := by
  -- >>> GAP g3 (core): one step, your tactic. Here `clamp` sits in the hypothesis `hc` only.
  clamp_cases
  -- <<< GAP g3

/-- `clamp_le_hi` applies: its hypothesis can be met. -/
theorem clamp_le_hi_witness : clamp 0 10 20 ≤ 10 := clamp_le_hi 0 10 20 (by decide)

/-- `lo_le_clamp` applies: its hypothesis can be met. -/
theorem lo_le_clamp_witness : 0 ≤ clamp 0 10 (-5) := lo_le_clamp 0 10 (-5) (by decide)

/-- `mem_of_clamp_eq` applies: its hypothesis can be met. -/
theorem mem_of_clamp_eq_witness : (0 : Int) ≤ 3 ∧ (3 : Int) ≤ 10 := mem_of_clamp_eq 0 10 3 (by decide)

end ClampTactic
