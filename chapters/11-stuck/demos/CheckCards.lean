-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CheckCards
The `#check` cards of chapter 11: each library fact a lesson uses, with the type Lean reports
for it. Read each type aloud before you use the fact. Lesson 11-01 uses the first four,
lesson 11-03 the rest.
-/
namespace CheckCards

-- 11-01

/-- info: ite_eq_left.{u} {c : Prop} {h : Decidable c} (hc : c) {α : Sort u} {t e : α} : (if c then t else e) = t -/
#guard_msgs in
#check ite_eq_left

/-- info: ite_eq_right.{u} {c : Prop} {h : Decidable c} (hnc : ¬c) {α : Sort u} {t e : α} : (if c then t else e) = e -/
#guard_msgs in
#check ite_eq_right

/-- info: Nat.dvd_mul_right (a b : Nat) : a ∣ a * b -/
#guard_msgs in
#check Nat.dvd_mul_right

/-- info: Nat.dvd_mul_left (a b : Nat) : a ∣ b * a -/
#guard_msgs in
#check Nat.dvd_mul_left

-- 11-03

/-- info: Nat.mod_lt (x : Nat) {y : Nat} (hy : 0 < y) : x % y < y -/
#guard_msgs in
#check Nat.mod_lt

/-- info: List.length_append.{u} {α : Type u} {as bs : List α} : (as ++ bs).length = as.length + bs.length -/
#guard_msgs in
#check List.length_append

/-- info: Nat.dvd_add {a b c : Nat} (h₁ : a ∣ b) (h₂ : a ∣ c) : a ∣ b + c -/
#guard_msgs in
#check Nat.dvd_add

/-- info: Nat.dvd_mul_right_of_dvd {a b : Nat} (h : a ∣ b) (c : Nat) : a ∣ b * c -/
#guard_msgs in
#check Nat.dvd_mul_right_of_dvd

/-- info: Nat.dvd_mul_left_of_dvd {a b : Nat} (h : a ∣ b) (c : Nat) : a ∣ c * b -/
#guard_msgs in
#check Nat.dvd_mul_left_of_dvd

end CheckCards
