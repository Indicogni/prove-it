-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EvenProductSearch
Lesson 11-03: the product of two consecutive numbers is even, proved with the two lemmas the
search found once each case had a fact to work from. Which lemma serves which case?
-/
namespace EvenProductSearch

/-- The product of two consecutive numbers is even. -/
theorem even_product (n : Nat) : 2 ∣ n * (n + 1) := by
  have h : 2 ∣ n ∨ 2 ∣ n + 1 := by omega -- @at s1
  rcases h with h | h -- @at s2
  · exact Nat.dvd_mul_right_of_dvd h (n + 1) -- @at s3
  · exact Nat.dvd_mul_left_of_dvd h n -- @at s4

end EvenProductSearch
