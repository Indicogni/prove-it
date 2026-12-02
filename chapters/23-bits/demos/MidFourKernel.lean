-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MidFourKernel
Lesson 23-05, the second of four checks of one claim: the same 4-bit midpoint claim as
`MidFourDecide`, checked with `decide +kernel`. Does the axiom list change?
-/
namespace MidFourKernel

/-- The safe midpoint at width 4. -/
def midSafe4 (lo hi : BitVec 4) : BitVec 4 := lo + (hi - lo) / 2

theorem midSafe4_in_range :
    ∀ lo hi : BitVec 4, lo ≤ hi → lo ≤ midSafe4 lo hi ∧ midSafe4 lo hi ≤ hi := by
  decide +kernel

/-- info: 'MidFourKernel.midSafe4_in_range' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms midSafe4_in_range

end MidFourKernel
