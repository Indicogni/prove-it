-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MidFourDecide
Lesson 23-05, the first of four checks of one claim: the safe midpoint of two 4-bit numbers with
`lo ≤ hi` lies between them. Here `decide` checks it. Which axioms does the proof depend on?
-/
namespace MidFourDecide

/-- The safe midpoint at width 4. -/
def midSafe4 (lo hi : BitVec 4) : BitVec 4 := lo + (hi - lo) / 2

theorem midSafe4_in_range :
    ∀ lo hi : BitVec 4, lo ≤ hi → lo ≤ midSafe4 lo hi ∧ midSafe4 lo hi ≤ hi := by
  decide

/-- info: 'MidFourDecide.midSafe4_in_range' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms midSafe4_in_range

end MidFourDecide
