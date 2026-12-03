-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BinaryByHand
Lesson 23-00: numerals in binary and in hexadecimal, a byte's worth of arithmetic, byte order, and
the size of a truth table. Natural numbers only. Work each value out on paper first, then put the
cursor at the end of the line and read the value in the Infoview.
-/
namespace BinaryByHand

-- Four binary digits. Which position is worth 1, and which is worth 8?
#eval 0b1011 -- @at bin

-- The same four digits, written in the opposite order.
#eval 0b1101 -- @at binReversed

-- A binary numeral with two digits.
#eval 0b10 -- @at binTwoDigits

-- The binary digits of eleven, as Lean lists them, most significant first.
#eval Nat.toDigits 2 11 -- @at digits

-- The hexadecimal digits of 255.
#eval Nat.toDigits 16 255 -- @at hexDigits

-- Six plus seven, added in binary column by column: 0110 + 0111. Which number, and which bits?
#eval 0b0110 + 0b0111 -- @at sixPlusSeven
#eval Nat.toDigits 2 13 -- @at thirteenBits

-- Hex place values: the digit B is eleven. Two hex digits, then four.
#eval 0xBB -- @at hexBB
#eval 11 * 16 + 11 -- @at hexBBByHand
#eval 0x01BB -- @at hex443
#eval 1 * 256 + 11 * 16 + 11 -- @at hex443ByHand

-- How many different values do eight bits hold?
#eval 2 ^ 8 -- @at byteValues

-- An 8-bit register adds 200 and 100. First the true sum, then what eight bits keep.
#eval 200 + 100 -- @at trueSum
#eval (200 + 100) % 256 -- @at wrapped

-- Division with remainder: 300 is how many 256s, and what is left over?
#eval 300 / 256 -- @at quot300
#eval 300 % 256 -- @at rem300

-- 3 minus 5 on eight bits. `Nat` subtraction stops at zero, so add 256 first.
#eval 3 - 5 -- @at natSub
#eval (3 + 256 - 5) % 256 -- @at wrapSub

-- A 32-bit value written as eight hex digits, two per byte.
#eval 0x0A0B0C0D -- @at word

-- One byte, two bytes, three bytes: how many values does each hold?
#eval 256 * 256 -- @at twoByteValues
#eval 256 * 256 * 256 -- @at threeByteValues

-- The four bytes of 0x0A0B0C0D, most significant first: divide away the lower bytes, keep one.
#eval [0x0A0B0C0D / (256 * 256 * 256) % 256, 0x0A0B0C0D / (256 * 256) % 256,
  0x0A0B0C0D / 256 % 256, 0x0A0B0C0D % 256] -- @at fourBytes

-- The first four bytes of every PNG image file, as a hex dump shows them.
#eval [0x89, 0x50, 0x4E, 0x47] -- @at pngMagic

-- The character P, as the number a file stores for it.
#eval 'P'.toNat -- @at charP

-- Port 443 is stored little-endian as the bytes 187, 1. Read them in the right order,
-- then in the wrong order, as if the first byte were the high one.
#eval 187 + 1 * 256 -- @at rightOrder
#eval 187 * 256 + 1 -- @at wrongOrder

-- The bytes 0xBB, 0x01 of a little-endian field: the first counts its value, the second 256 times its value.
#eval 0xBB + 0x01 * 256 -- @at leHexBytes

-- Rows of a truth table: three yes-or-no variables, then the 128 bits of two 64-bit words.
#eval 2 ^ 3 -- @at rows3
#eval 2 ^ 128 -- @at rows128

-- Finding a factor of 91 takes a search. Checking a proposed factor takes one multiplication.
#eval 7 * 13 -- @at factorCheck

end BinaryByHand
