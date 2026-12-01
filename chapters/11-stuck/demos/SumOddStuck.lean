-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SumOddStuck
Lesson 11-05: the sum of the first `n` odd numbers, 1 + 3 + ⋯ + (2n − 1), is a perfect square.
The proof by induction takes the square root `k` from the induction hypothesis and offers
`k + 1` for the next step. Why can it not finish?
-/
namespace SumOddStuck

/-- The sum of the first `n` odd numbers. -/
def sumOdd : Nat → Nat
  | 0 => 0
  | n + 1 => sumOdd n + (2 * n + 1)

/-- The sum of the first `n` odd numbers is a square. -/
theorem sumOdd_square (n : Nat) : ∃ k, sumOdd n = k * k := by
  induction n with -- @at s1
  | zero => exact ⟨0, rfl⟩ -- @at s2
  | succ m ih =>
    obtain ⟨k, hk⟩ := ih -- @at s3
    show ∃ j, sumOdd m + (2 * m + 1) = j * j -- @at s4
    refine ⟨k + 1, ?_⟩ -- @at s5
    omega -- @at s6

end SumOddStuck
