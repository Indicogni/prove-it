-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Tactic.BVDecide
/-!
# WideFlags
Lesson 23-03, Core 23-03-ex2. The file service's permission flags in a 64-bit word instead of a
byte: `2 ^ 64` permission words, too many to try one by one, so the proof is `bv_decide`. Run
`./prove axioms` on this file and on your byte proofs. Which list has a name the other lacks, and
whose run does that name record?
-/
namespace WideFlags

/-- Grant the permissions whose bits are set in `flag`. -/
def setFlag (perms flag : UInt64) : UInt64 := perms ||| flag

/-- Does `perms` hold every permission whose bit is set in `flag`? -/
def hasFlag (perms flag : UInt64) : Bool := perms &&& flag == flag

/-- Granting a set of permissions and then checking it says yes, for every 64-bit word. -/
theorem hasFlag_setFlag (perms flag : UInt64) : hasFlag (setFlag perms flag) flag = true := by
  unfold hasFlag setFlag
  bv_decide

end WideFlags
