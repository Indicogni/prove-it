-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SimpUnfoldsListed
Lesson 10-01. A definition of your own is not in the default simp set: `simp` does not unfold
`totalWait` unless the call lists it, and with nothing else to rewrite it says so. Listed in the
brackets, the definition's equations become rewrite rules for that call. `#guard_msgs` pins the
message.
-/
namespace SimpUnfoldsListed

/-- The total wait of a retry schedule: the sum of its delays, in milliseconds. -/
def totalWait : List Nat → Nat
  | [] => 0
  | d :: ds => d + totalWait ds

/-- error: `simp` made no progress -/
#guard_msgs in
example (d : Nat) : totalWait [d] = d := by
  simp

/-- The same goal, with the definition listed. -/
theorem totalWait_single (d : Nat) : totalWait [d] = d := by
  simp [totalWait] -- @at u1

end SimpUnfoldsListed
