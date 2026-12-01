-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ColonHasType
Lesson 03-01. The colon in `double 3 : Nat`, in `double 3 = 6 : Prop` and in
`double_three : double 3 = 6`. Read each `#check` line aloud before you read its output.
-/
namespace ColonHasType

/-- `double n` is `n + n`. -/
def double (n : Nat) : Nat := n + n

/-- info: double 3 : Nat -/
#guard_msgs in
#check double 3

/-- info: double 3 = 6 : Prop -/
#guard_msgs in
#check double 3 = 6

/-- The test from lesson 01-05, as a named theorem. -/
theorem double_three : double 3 = 6 := by
  rfl

/-- info: ColonHasType.double_three : double 3 = 6 -/
#guard_msgs in
#check double_three

/-- A second theorem with the same statement. Its proof is the name of the first one. -/
theorem again : double 3 = 6 := double_three

/-- info: ColonHasType.again : double 3 = 6 -/
#guard_msgs in
#check again

/-- A hypothesis `h : p` handed back unchanged. -/
theorem keep (p : Prop) (h : p) : p := h

/-- info: ColonHasType.keep (p : Prop) (h : p) : p -/
#guard_msgs in
#check keep

end ColonHasType
