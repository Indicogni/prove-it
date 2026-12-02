-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ImplementedByType
Lesson 25-04: what does Lean check when `@[implemented_by]` attaches a function to a definition?
Here the attached function prints the checksum as text instead of returning a number.
-/
namespace ImplementedByType

/-- A function that renders the bytes as text, not a checksum at all. -/
def checksumText (bytes : List Nat) : String :=
  toString bytes

/--
error: Invalid `implemented_by` argument `ImplementedByType.checksumText`: `ImplementedByType.checksumText` has type
  List Nat → String
but `checksum` has type
  List Nat → Nat
-/
#guard_msgs in
@[implemented_by checksumText]
def checksum : List Nat → Nat
  | [] => 0
  | b :: bs => (b + checksum bs) % 256

end ImplementedByType
