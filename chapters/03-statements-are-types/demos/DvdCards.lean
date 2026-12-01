-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DvdCards
Lesson 03-04. The two library facts about divisibility on `Nat` that this chapter uses, as Lean
states them, and two more about 0. Read each one as a sentence before you read on: what does it
take, and what does it give?
-/
namespace DvdCards

/-- info: Nat.dvd_refl (a : Nat) : a ∣ a -/
#guard_msgs in
#check Nat.dvd_refl

/-- info: Nat.dvd_trans {a b c : Nat} (h₁ : a ∣ b) (h₂ : b ∣ c) : a ∣ c -/
#guard_msgs in
#check Nat.dvd_trans

/-- info: Nat.dvd_zero (a : Nat) : a ∣ 0 -/
#guard_msgs in
#check Nat.dvd_zero

/-- info: Nat.eq_zero_of_zero_dvd {a : Nat} (h : 0 ∣ a) : a = 0 -/
#guard_msgs in
#check Nat.eq_zero_of_zero_dvd

/-- info: 3 ∣ 12 : Prop -/
#guard_msgs in
#check 3 ∣ 12

end DvdCards
