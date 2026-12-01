-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PrivateNames
Lesson 01-06: a `private` definition can be used inside the file that declares it. What does
`#print` show about it? Graded course files never use `private`; the lesson explains why.
-/
namespace PrivateNames

/-- A helper meant for this file only. -/
private def secretFactor : Nat := 3

/-- Uses the private helper inside the same file. -/
def triple (n : Nat) : Nat := secretFactor * n

/-- info: 42 -/
#guard_msgs in
#eval triple 14

/--
info: private def PrivateNames.secretFactor : Nat :=
3
-/
#guard_msgs in
#print secretFactor

end PrivateNames
