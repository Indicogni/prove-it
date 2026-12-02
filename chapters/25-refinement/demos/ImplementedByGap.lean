-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ImplementedByGap
Lesson 25-04: an 8-bit additive checksum (the sum of the bytes, modulo 256), as a spec, and a
faster loop someone attached to it with `@[implemented_by]`. Lean proves a fact about the
checksum of `[1, 2, 3]`, and `#eval` prints the checksum of `[1, 2, 3]`. Do they agree? Which
function does each one look at?
-/
namespace ImplementedByGap

/-- The fast version: one left fold over the bytes. -/
def checksumFast (bytes : List Nat) : Nat :=
  bytes.dropLast.foldl (· + ·) 0 % 256

/-- The spec: the sum of the bytes, modulo 256, one byte at a time. Compiled code runs
`checksumFast` in its place. -/
@[implemented_by checksumFast]
def checksum : List Nat → Nat
  | [] => 0
  | b :: bs => (b + checksum bs) % 256

/-- The kernel's answer. -/
theorem checksum_123 : checksum [1, 2, 3] = 6 := by
  decide

/-- info: 3 -/
#guard_msgs in
#eval checksum [1, 2, 3]

/-- info: 'ImplementedByGap.checksum_123' does not depend on any axioms -/
#guard_msgs in
#print axioms checksum_123

#eval checksum [1, 2, 3] -- @at compiled

end ImplementedByGap
