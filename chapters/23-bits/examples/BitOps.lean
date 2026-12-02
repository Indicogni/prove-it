-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BitOps
Lesson 23-03. A byte is a row of eight bits, and `&&&`, `|||` and `^^^` work on the rows bit by
bit. Predict each value: first the three operations on the same two rows, then the jobs they do
in real code (keep the low bits with a mask, set a permission bit, flip a bit, pick a slot of a
ring buffer of 1024 slots). Only `UInt8` and `UInt64` words; no shifts yet.
-/
namespace BitOps

-- The rows 1100 and 1010, combined bit by bit.
#eval (0b1100 : UInt8) &&& 0b1010 -- @at and
#eval (0b1100 : UInt8) ||| 0b1010 -- @at or
#eval (0b1100 : UInt8) ^^^ 0b1010 -- @at xor

-- A mask: keep the low four bits of the byte 0xA7.
#eval (0xA7 : UInt8) &&& 0x0F -- @at lowNibble

-- Permission bits: read is 0b001, write 0b010, execute 0b100. Grant execute to read-only.
#eval (0b001 : UInt8) ||| 0b100 -- @at grant

-- Does read-and-execute include write? Keep only the write bit and compare.
#eval ((0b101 : UInt8) &&& 0b010) == 0b010 -- @at hasWrite

-- Grant write to read-and-execute, then test write on the new word.
#eval (0b101 : UInt8) ||| 0b010 -- @at grantWrite
#eval ((0b101 : UInt8) ||| 0b010) &&& 0b010 -- @at testWrite

-- Flip the execute bit of read-and-execute.
#eval (0b101 : UInt8) ^^^ 0b100 -- @at toggle

-- The slot of entry 1030 in a ring buffer of 1024 slots, two ways.
#eval (1030 : UInt64) &&& 1023 -- @at slotMask
#eval (1030 : UInt64) % 1024 -- @at slotMod

end BitOps
