-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SumOddSquare
Lesson 11-05: the sum of the first `n` odd numbers is a square, proved by first proving which
square it is. What does the stronger statement tell the induction step that the weaker one did
not?
-/
namespace SumOddSquare

/-- The sum of the first `n` odd numbers. -/
def sumOdd : Nat → Nat
  | 0 => 0
  | n + 1 => sumOdd n + (2 * n + 1)

/-- The stronger statement: the sum of the first `n` odd numbers is `n * n`. -/
theorem sumOdd_eq (n : Nat) : sumOdd n = n * n := by
  induction n with -- @at s1
  | zero => rfl -- @at s2
  | succ m ih =>
    show sumOdd m + (2 * m + 1) = (m + 1) * (m + 1) -- @at s3
    rw [ih, Nat.add_mul, Nat.mul_add] -- @at s4
    omega -- @at s5

/-- The original claim: the witness is `n` itself. -/
theorem sumOdd_square (n : Nat) : ∃ k, sumOdd n = k * k :=
  ⟨n, sumOdd_eq n⟩

end SumOddSquare
