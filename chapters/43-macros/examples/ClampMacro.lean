-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ClampMacro
Lesson 43-03: a tactic `clamp_cases`, named once with `macro` and used on the two bounds of
chapter 00's clamp. A third proof writes out the steps the tactic stands for; a fourth starts with
a second macro, `intro_h`, that introduces a hypothesis. Step through each proof: what does one
use of a macro do to the goal, and what is the new hypothesis called?
-/
namespace ClampMacro

/-- The clamp of chapter 00: below `lo` gives `lo`, above `hi` gives `hi`, otherwise `x`. -/
def clamp (lo hi x : Int) : Int := if x < lo then lo else if hi < x then hi else x

/-- `clamp_cases` stands for `unfold clamp` followed by `grind`. -/
macro "clamp_cases" : tactic => `(tactic| (unfold clamp; grind))

/-- The upper bound, in one step. -/
theorem clamp_le_hi (lo hi x : Int) (h : lo ≤ hi) : clamp lo hi x ≤ hi := by
  clamp_cases -- @at c1

/-- The lower bound, from the same tactic. -/
theorem lo_le_clamp (lo hi x : Int) (h : lo ≤ hi) : lo ≤ clamp lo hi x := by
  clamp_cases -- @at c2

/-- The upper bound again, with the two steps written out. -/
theorem clamp_le_hi_by_hand (lo hi x : Int) (h : lo ≤ hi) : clamp lo hi x ≤ hi := by
  unfold clamp -- @at u1
  grind -- @at u2

/-- `intro_h` stands for `intro h`. -/
macro "intro_h" : tactic => `(tactic| intro h)

/-- The upper bound with its hypothesis as a premise, introduced by `intro_h`. -/
theorem clamp_le_hi_of (lo hi x : Int) : lo ≤ hi → clamp lo hi x ≤ hi := by
  intro_h -- @at i1
  clamp_cases -- @at i2

end ClampMacro
