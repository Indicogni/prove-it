-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MidSafeKernelEight
Lesson 23-05: the 8-bit claim on which `decide` ran out of time in `MidSafeDecideEight`, now
checked with `decide +kernel`. Does it finish, and what does the axiom list say?
-/
namespace MidSafeKernelEight

/-- The safe midpoint at width 8. -/
def midSafe8 (lo hi : UInt8) : UInt8 := lo + (hi - lo) / 2

theorem midSafe8_in_range :
    ∀ lo hi : UInt8, lo ≤ hi → lo ≤ midSafe8 lo hi ∧ midSafe8 lo hi ≤ hi := by
  decide +kernel

/-- info: 'MidSafeKernelEight.midSafe8_in_range' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms midSafe8_in_range

end MidSafeKernelEight
