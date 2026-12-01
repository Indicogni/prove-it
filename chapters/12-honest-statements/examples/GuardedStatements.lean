-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GuardedStatements
Lesson 12-03's worked examples. Each paper law below fails, or holds for a junk reason, at the
inputs where paper says nothing; a guard hypothesis keeps the statement on the other inputs.
`div_self_fails` refutes the unguarded law `a / a = 1`. `withdraw_conserves` and `double_average`
carry their guards, and each has a witness: the theorem applied where its guard holds. The file
leaves out the average of a list; its guard `xs ≠ []` is discussed in the lesson.
-/
namespace GuardedStatements

/-- Take `amt` from `bal`. -/
def withdraw (bal amt : Nat) : Nat := bal - amt

/-- The average of two natural numbers, rounded down (lesson 01-03). -/
def average (a b : Nat) : Nat := (a + b) / 2

/-- `a / a = 1` for every `a`? Try the one input where paper has no answer. -/
theorem div_self_fails : ¬ ∀ a : Nat, a / a = 1 := by
  intro h -- @at s1
  have h0 := h 0 -- @at s2
  contradiction -- @at s3

/-- With the guard `amt ≤ bal`, no money appears or disappears. -/
theorem withdraw_conserves (bal amt : Nat) (h : amt ≤ bal) : withdraw bal amt + amt = bal := by
  unfold withdraw -- @at s4
  omega -- @at s5

/-- With the guard `2 ∣ a + b`, read "2 divides a + b", twice the average is the sum. -/
theorem double_average (a b : Nat) (h : 2 ∣ a + b) : 2 * average a b = a + b := by
  unfold average -- @at s6
  omega -- @at s7

/-- Witness for `withdraw_conserves`: a balance of 20 and a withdrawal of 5. -/
theorem withdraw_conserves_witness : withdraw 20 5 + 5 = 20 :=
  withdraw_conserves 20 5 (by decide)

/-- Witness for `double_average`: 3 and 5, whose sum 8 is even. -/
theorem double_average_witness : 2 * average 3 5 = 3 + 5 :=
  double_average 3 5 (by decide)

end GuardedStatements
