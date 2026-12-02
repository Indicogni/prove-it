-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Tactic.BVDecide
/-!
# AvgBits
Lesson 23-04. The floor average of two 64-bit words, computed from their bits so that nothing can
wrap and the order of the two words does not matter. First the shift, then the pieces of the
trick on small numbers, then a pair near the top of the range. Is the bit trick the same function
as the safe midpoint when `lo ≤ hi`? Nothing here says which inputs a real caller passes.
-/
namespace AvgBits

/-- A midpoint that does not wrap when `lo ≤ hi`. -/
def midSafe (lo hi : UInt64) : UInt64 := lo + (hi - lo) / 2

/-- The floor average by bits: the bits the two words share, plus half of the bits where they
differ. -/
def avgBits (a b : UInt64) : UInt64 := (a &&& b) + ((a ^^^ b) >>> 1)

-- Shift right by one: every bit moves one place right, and the lowest bit falls off.
#eval (0b1101 : UInt8) >>> 1 -- @at shr

/-- The four low bits of `x` as text, most significant first: `16 + x` has five binary digits,
and the first one is dropped. -/
def bits4 (x : Nat) : String := String.ofList ((Nat.toDigits 2 (16 + x % 16)).drop 1)

-- 12 and 10 as rows of four bits, and the two rows the trick combines.
#eval bits4 12 -- @at bits12
#eval bits4 10 -- @at bits10
#eval bits4 (12 &&& 10) -- @at bitsShared
#eval bits4 (12 ^^^ 10) -- @at bitsDiffer

-- The pieces of the trick for 12 and 10.
#eval (12 : UInt64) &&& 10 -- @at shared
#eval (12 : UInt64) ^^^ 10 -- @at differ
#eval 2 * ((12 : UInt64) &&& 10) + ((12 : UInt64) ^^^ 10) -- @at carry
#eval avgBits 12 10 -- @at small

-- A pair near the top of the range, in both orders.
#eval avgBits 0xFFFF_FFFF_FFFF_FFF0 0xFFFF_FFFF_FFFF_FFFE -- @at top
#eval avgBits 0xFFFF_FFFF_FFFF_FFFE 0xFFFF_FFFF_FFFF_FFF0 -- @at topSwapped
#eval midSafe 0xFFFF_FFFF_FFFF_FFF0 0xFFFF_FFFF_FFFF_FFFE -- @at topSafe

/-- When `lo ≤ hi`, the bit trick and the safe midpoint are the same function. -/
theorem avgBits_eq_midSafe (lo hi : UInt64) (h : lo ≤ hi) : avgBits lo hi = midSafe lo hi := by
  unfold avgBits midSafe
  bv_decide

end AvgBits
