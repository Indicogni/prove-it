-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FastDiffers
Lesson 25-04: the pull request that attached `checksumFast` to `checksum` said "same function,
faster". Here that claim is asked of Lean at one input, `[1, 2, 3]`. What does `decide` report?
-/
namespace FastDiffers

/-- The fast version: one left fold over the bytes. -/
def checksumFast (bytes : List Nat) : Nat :=
  bytes.dropLast.foldl (· + ·) 0 % 256

/-- The spec: the sum of the bytes, modulo 256, one byte at a time. -/
def checksum : List Nat → Nat
  | [] => 0
  | b :: bs => (b + checksum bs) % 256

/-- "Same function": asked at one input. -/
example : checksumFast [1, 2, 3] = checksum [1, 2, 3] := by
  decide

end FastDiffers
