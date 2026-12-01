-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TestAsTheorem
Lesson 01-05: the test `double 3 = 6` written three ways as a statement with a proof, and the
false test `double 3 = 7` written the same three ways. Which proofs does Lean accept, and what does
each refusal say?
-/
namespace TestAsTheorem

/-- `double n` is `n + n`. -/
def double (n : Nat) : Nat := n + n

example : double 3 = 6 := rfl

example : double 3 = 6 := by rfl

example : double 3 = 6 := by decide

/--
error: Type mismatch
  rfl
has type
  ?m.7 = ?m.7
but is expected to have type
  double 3 = 7
-/
#guard_msgs in
example : double 3 = 7 := rfl

/--
error: Tactic `rfl` failed: The left-hand side
  double 3
is not definitionally equal to the right-hand side
  7

⊢ double 3 = 7
-/
#guard_msgs in
example : double 3 = 7 := by rfl

/--
error: Tactic `decide` proved that the proposition
  double 3 = 7
is false
-/
#guard_msgs in
example : double 3 = 7 := by decide

/-- A test with a name. -/
theorem double_three : double 3 = 6 := by decide

/-- info: TestAsTheorem.double_three : double 3 = 6 -/
#guard_msgs in
#check double_three

end TestAsTheorem
