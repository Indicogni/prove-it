-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EvenProduct
Lesson 11-01: the product of two consecutive numbers is even. `omega` alone stops on it; the
proof below first states a fact `omega` can prove, then uses it once in each case. Where does
the multiplication get handled?
-/
namespace EvenProduct

/-- Of two consecutive numbers, one is even. Linear: `omega` proves it. -/
theorem two_dvd_or_succ (n : Nat) : 2 ∣ n ∨ 2 ∣ n + 1 := by
  omega -- @at h1

/-- The product of two consecutive numbers is even. -/
theorem even_product (n : Nat) : 2 ∣ n * (n + 1) := by
  rcases two_dvd_or_succ n with h | h -- @at s1
  · exact Nat.dvd_trans h (Nat.dvd_mul_right n (n + 1)) -- @at s2
  · exact Nat.dvd_trans h (Nat.dvd_mul_left (n + 1) n) -- @at s3

end EvenProduct
