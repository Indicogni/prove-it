-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# MidFourNative
Read, do not write: `native_decide` is never allowed in graded work. Lesson 23-05, the third of
four checks of one claim: the same 4-bit midpoint claim, decided by running compiled code
instead of asking the kernel. What does the axiom list say?
-/
namespace MidFourNative

/-- The safe midpoint at width 4. -/
def midSafe4 (lo hi : BitVec 4) : BitVec 4 := lo + (hi - lo) / 2

theorem midSafe4_in_range :
    ∀ lo hi : BitVec 4, lo ≤ hi → lo ≤ midSafe4 lo hi ∧ midSafe4 lo hi ≤ hi := by
  native_decide

#print axioms midSafe4_in_range

end MidFourNative
