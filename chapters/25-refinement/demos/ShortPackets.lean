-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ShortPackets
Lesson 25-04, read-the-state item: the checksum spec with the teammate's fast version attached by
`@[implemented_by]`, as in `ImplementedByGap.lean`, asked about two short packets: one byte, and
no bytes at all. What does the kernel prove, and what does the program print, for each?
-/
namespace ShortPackets

/-- The fast version: one left fold over the bytes. -/
def checksumFast (bytes : List Nat) : Nat :=
  bytes.dropLast.foldl (· + ·) 0 % 256

/-- The spec: the sum of the bytes, modulo 256, one byte at a time. Compiled code runs
`checksumFast` in its place. -/
@[implemented_by checksumFast]
def checksum : List Nat → Nat
  | [] => 0
  | b :: bs => (b + checksum bs) % 256

/-- The kernel's answer for a one-byte packet. -/
theorem checksum_5 : checksum [5] = 5 := by
  decide

/-- The kernel's answer for an empty packet. -/
theorem checksum_empty : checksum [] = 0 := by
  decide

/-- info: 0 -/
#guard_msgs in
#eval checksum [5]

/-- info: 0 -/
#guard_msgs in
#eval checksum []

/-- info: 'ShortPackets.checksum_5' does not depend on any axioms -/
#guard_msgs in
#print axioms checksum_5

#eval checksum [5] -- @at oneByte
#eval checksum [] -- @at empty

end ShortPackets
