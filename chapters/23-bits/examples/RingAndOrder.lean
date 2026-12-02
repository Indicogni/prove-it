-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RingAndOrder
Lesson 23-01. Addition and multiplication on `UInt64` are clock arithmetic: they agree with `Nat`
up to a multiple of `2 ^ 64`. Comparison and division do not work on the clock: they read the
number a word holds, between 0 and `2 ^ 64 - 1`. Predict each value: does adding the same number
to both sides keep a comparison true? What is left of `2 ^ 64` modulo 9? What is a number divided
by zero?
-/
namespace RingAndOrder

-- 0 is at most the largest word. Add 1 to both sides: is the comparison still true?
#eval (0 : UInt64) ≤ 0xFFFF_FFFF_FFFF_FFFF -- @at zeroLeMax
#eval (0 : UInt64) + 1 ≤ 0xFFFF_FFFF_FFFF_FFFF + 1 -- @at shiftedLe
#eval (0xFFFF_FFFF_FFFF_FFFF : UInt64) + 1 -- @at maxPlusOne

-- `0x8000_0000_0000_0000` is `2 ^ 63`. Add it to itself as words, then compare remainders mod 9.
#eval 0x8000_0000_0000_0000 == 2 ^ 63 -- @at twoPow63
#eval (0x8000_0000_0000_0000 : UInt64) + 0x8000_0000_0000_0000 -- @at halfPlusHalf
#eval 2 ^ 64 % 9 -- @at trueMod9

-- Division by zero, on words and on natural numbers.
#eval (7 : UInt64) / 0 -- @at divZeroWord
#eval (7 : Nat) / 0 -- @at divZeroNat

end RingAndOrder
