-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Tactic.BVDecide
/-!
# MidFourBv
Lesson 23-05, the last of four checks of one claim: the same 4-bit midpoint claim, unfolded and
given to `bv_decide`. Compare its axiom list with the three others.
-/
namespace MidFourBv

/-- The safe midpoint at width 4. -/
def midSafe4 (lo hi : BitVec 4) : BitVec 4 := lo + (hi - lo) / 2

theorem midSafe4_in_range :
    ∀ lo hi : BitVec 4, lo ≤ hi → lo ≤ midSafe4 lo hi ∧ midSafe4 lo hi ≤ hi := by
  unfold midSafe4
  bv_decide

#print axioms midSafe4_in_range

end MidFourBv
