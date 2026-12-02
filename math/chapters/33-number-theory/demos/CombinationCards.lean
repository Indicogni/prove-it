-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# CombinationCards
The divisibility facts behind lesson 33-02's worked proof, and two more library names: one a
search may find for consecutive numbers, one that computes Bézout's coefficients as a pair. What
does each one say, and about which kind of number?
-/
namespace CombinationCards

/-- info: Nat.dvd_add {a b c : ℕ} (h₁ : a ∣ b) (h₂ : a ∣ c) : a ∣ b + c -/
#guard_msgs in
#check Nat.dvd_add

/-- info: Nat.dvd_mul_right_of_dvd {a b : ℕ} (h : a ∣ b) (c : ℕ) : a ∣ b * c -/
#guard_msgs in
#check Nat.dvd_mul_right_of_dvd

/-- info: Nat.coprime_self_add_right {m n : ℕ} : m.Coprime (m + n) ↔ m.Coprime n -/
#guard_msgs in
#check Nat.coprime_self_add_right

/-- info: Nat.xgcd (x y : ℕ) : ℤ × ℤ -/
#guard_msgs in
#check Nat.xgcd

#eval Nat.xgcd 252 198 -- @at xgcd

end CombinationCards
