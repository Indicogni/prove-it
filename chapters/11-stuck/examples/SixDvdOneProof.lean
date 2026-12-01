-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SixDvdOneProof
Lesson 11-04: "6 divides the product of three consecutive numbers", proved in one piece, with
the factor 2 and the factor 3 as `have` steps inside the proof instead of lemmas. Compare it with
`SixDvd`, the same proof as a plan of lemmas. Which version would you rather read, search or
reuse?
-/
namespace SixDvdOneProof

/-- 6 divides the product of any three consecutive numbers. -/
theorem six_dvd_prod (n : Nat) : 6 ∣ n * (n + 1) * (n + 2) := by
  have h2 : 2 ∣ n * (n + 1) * (n + 2) := by -- @at o1
    have h : 2 ∣ n ∨ 2 ∣ n + 1 := by omega
    rcases h with h | h
    · exact Nat.dvd_mul_right_of_dvd (Nat.dvd_mul_right_of_dvd h (n + 1)) (n + 2)
    · exact Nat.dvd_mul_right_of_dvd (Nat.dvd_mul_left_of_dvd h n) (n + 2)
  have h3 : 3 ∣ n * (n + 1) * (n + 2) := by -- @at o2
    have h : 3 ∣ n ∨ 3 ∣ n + 1 ∨ 3 ∣ n + 2 := by omega
    rcases h with h | h | h
    · exact Nat.dvd_mul_right_of_dvd (Nat.dvd_mul_right_of_dvd h (n + 1)) (n + 2)
    · exact Nat.dvd_mul_right_of_dvd (Nat.dvd_mul_left_of_dvd h n) (n + 2)
    · exact Nat.dvd_mul_left_of_dvd h (n * (n + 1))
  omega -- @at o3

end SixDvdOneProof
