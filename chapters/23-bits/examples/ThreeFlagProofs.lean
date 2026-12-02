-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Tactic.BVDecide
/-!
# ThreeFlagProofs
Lesson 23-03, read-the-state item 23-03-st. Three small claims about permission flags, proved
three ways: `decide` on 4-bit words, and `bv_decide` twice on 64-bit words. All three build. Run
`./prove axioms` on this file and compare the three axiom lists: which proof ran the SAT solver,
and which did not need it?
-/
namespace ThreeFlagProofs

/-- Grant the permissions whose bits are set in `flag`. -/
def setFlag (perms flag : UInt64) : UInt64 := perms ||| flag

/-- Does `perms` hold every permission whose bit is set in `flag`? -/
def hasFlag (perms flag : UInt64) : Bool := perms &&& flag == flag

/-- On 4-bit words: after `perms ||| flag`, keeping the bits of `flag` gives `flag` back. -/
theorem flag4_kept : ∀ perms flag : BitVec 4, (perms ||| flag) &&& flag = flag := by
  decide

/-- Granting no permission at all, the flag word 0, leaves the permission word as it was. -/
theorem setFlag_zero (perms : UInt64) : setFlag perms 0 = perms := by
  unfold setFlag
  bv_decide

/-- Granting one permission never takes away another one the user already had. -/
theorem setFlag_keeps (perms flag other : UInt64) :
    hasFlag perms other = true → hasFlag (setFlag perms flag) other = true := by
  unfold hasFlag setFlag
  bv_decide

end ThreeFlagProofs
