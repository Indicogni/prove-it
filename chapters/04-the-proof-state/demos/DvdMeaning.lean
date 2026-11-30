-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DvdMeaning
Lesson 04-01. What does Lean mean by `a ∣ b` on `Nat`? `#print` shows the definition behind the
symbol, and two library facts say what it gives for 0. Every output is pinned with `#guard_msgs`.
-/
namespace DvdMeaning

/--
info: @[instance_reducible] def Nat.instDvd : Dvd Nat :=
{ dvd := fun a b => ∃ c, b = a * c }
-/
#guard_msgs in
#print Nat.instDvd

/-- info: Nat.dvd_zero (a : Nat) : a ∣ 0 -/
#guard_msgs in
#check Nat.dvd_zero

/-- info: Nat.eq_zero_of_zero_dvd {a : Nat} (h : 0 ∣ a) : a = 0 -/
#guard_msgs in
#check Nat.eq_zero_of_zero_dvd

end DvdMeaning
