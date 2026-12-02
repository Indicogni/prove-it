-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Tactic.BVDecide
/-!
# DeciderTerritory
Lesson 23-05's Tactic Predictor: five goals from this chapter, one per anchor. At each anchor,
four tactics could take the step: `decide`, `decide +kernel`, `omega` and `bv_decide`, and at the
second goal `grind` too. Which of them close the goal, which stop, and why? Every goal is closed
by at least one of them.
-/
namespace DeciderTerritory

/-- The safe midpoint at width 4: halve the gap, then add it to `lo`. -/
def midSafe4 (lo hi : BitVec 4) : BitVec 4 := lo + (hi - lo) / 2

/-- The safe midpoint of two byte offsets into a log file. -/
def midSafe (lo hi : UInt64) : UInt64 := lo + (hi - lo) / 2

/-- The affordability check as shipped: it adds before it compares. -/
def canAfford (bal cost fee : UInt64) : Bool := cost + fee ≤ bal

/-- Every pair of 4-bit offsets with `lo ≤ hi`: does the midpoint stay between them? -/
theorem midSafe4_in_range :
    ∀ lo hi : BitVec 4, lo ≤ hi → lo ≤ midSafe4 lo hi ∧ midSafe4 lo hi ≤ hi := by
  decide -- @at t1

/-- The same claim for two 64-bit offsets. -/
theorem midSafe_in_range (lo hi : UInt64) (h : lo ≤ hi) :
    lo ≤ midSafe lo hi ∧ midSafe lo hi ≤ hi := by
  unfold midSafe
  bv_decide -- @at t2

/-- The chapter's opening example, as a closed claim: balance 100, price `2 ^ 64 - 1`, fee 2. -/
theorem hook_approves : canAfford 100 (2 ^ 64 - 1) 2 = true := by
  decide +kernel -- @at t3

/-- A record index that leaves 5 when divided by 6: what does it leave when divided by 3? -/
theorem mod_three_of_mod_six (n : Nat) (h : n % 6 = 5) : n % 3 = 2 := by
  omega -- @at t4

/-- An odd 64-bit word, squared: what is left when the square is divided by 8? -/
theorem odd_square_mod_eight (x : UInt64) (h : x % 2 = 1) : x * x % 8 = 1 := by
  bv_decide -- @at t5

end DeciderTerritory
