-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
import Std.Tactic.BVDecide
/-!
# FourFootprints
Read, do not write: one proof below uses `native_decide`, which graded work never allows.
Read-the-state item 23-05-st. Four checks of one claim about 4-bit words: the bit trick for the
average agrees with the safe midpoint whenever `a ≤ b`. Run `./prove axioms` on this file and
read the four axiom lists before you read the four proofs. Which decider made each list?
-/
namespace FourFootprints

/-- The average of two 4-bit words, from their shared bits plus half of their differing bits. -/
def avgBits4 (a b : BitVec 4) : BitVec 4 := (a &&& b) + ((a ^^^ b) >>> 1)

/-- The safe midpoint at width 4. -/
def midSafe4 (a b : BitVec 4) : BitVec 4 := a + (b - a) / 2

theorem check_p : ∀ a b : BitVec 4, a ≤ b → avgBits4 a b = midSafe4 a b := by
  native_decide

theorem check_q : ∀ a b : BitVec 4, a ≤ b → avgBits4 a b = midSafe4 a b := by
  decide

theorem check_r : ∀ a b : BitVec 4, a ≤ b → avgBits4 a b = midSafe4 a b := by
  unfold avgBits4 midSafe4
  bv_decide

theorem check_s : ∀ a b : BitVec 4, a ≤ b → avgBits4 a b = midSafe4 a b := by
  decide +kernel

end FourFootprints
