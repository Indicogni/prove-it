-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Bounds
Stretch (code) for lesson 43-03: one tactic, `bounds`, for range facts about three small
functions that guard values in programs: `clamp`, saturating subtraction and the next index of a
ring buffer. Each function gets its own rule, so that a fourth function later needs one more rule
and no change to the others. The course's hidden checks use `bounds` on facts you have not seen.
-/
namespace Bounds

/-- The clamp of chapter 00: below `lo` gives `lo`, above `hi` gives `hi`, otherwise `x`. -/
def clamp (lo hi x : Int) : Int := if x < lo then lo else if hi < x then hi else x

/-- Saturating subtraction: `a - b` when `b ≤ a`, and `0` instead of going below zero. -/
def satSub (a b : Nat) : Nat := if b ≤ a then a - b else 0

/-- The index after `i` in a ring buffer of `n` slots: `i + 1`, or back to `0` at the end. -/
def nextIndex (i n : Nat) : Nat := if i + 1 < n then i + 1 else 0

-- >>> GAP s1 (stretch): the tactic `bounds`, declared with `syntax`, with one `macro_rules` rule per function.
syntax "bounds" : tactic

macro_rules
  | `(tactic| bounds) => `(tactic| (simp only [clamp] at *; grind))
macro_rules
  | `(tactic| bounds) => `(tactic| (simp only [satSub] at *; grind))
macro_rules
  | `(tactic| bounds) => `(tactic| (simp only [nextIndex] at *; grind))
-- <<< GAP s1

/-- The upper bound of `clamp`. -/
theorem clamp_le_hi (lo hi x : Int) (h : lo ≤ hi) : clamp lo hi x ≤ hi := by
  -- >>> GAP g1 (stretch): one step, your tactic.
  bounds
  -- <<< GAP g1

/-- Saturating subtraction never exceeds what it starts from. -/
theorem satSub_le (a b : Nat) : satSub a b ≤ a := by
  -- >>> GAP g2 (stretch): one step, your tactic.
  bounds
  -- <<< GAP g2

/-- The next index stays inside a buffer with at least one slot. -/
theorem nextIndex_lt (i n : Nat) (h : 0 < n) : nextIndex i n < n := by
  -- >>> GAP g3 (stretch): one step, your tactic.
  bounds
  -- <<< GAP g3

/-- `clamp_le_hi` applies: its hypothesis can be met. -/
theorem clamp_le_hi_witness : clamp 0 10 20 ≤ 10 := clamp_le_hi 0 10 20 (by decide)

/-- `nextIndex_lt` applies: its hypothesis can be met. -/
theorem nextIndex_lt_witness : nextIndex 7 8 < 8 := nextIndex_lt 7 8 (by decide)

end Bounds
