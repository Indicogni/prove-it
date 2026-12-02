-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# WitnessCards
The library facts lesson 33-01 uses to move between a remainder test and a divisibility statement,
and between `some q` and `q`. Read each name, then its type: what does it take, and what does it
give back?
-/
namespace WitnessCards

/-- info: Nat.Prime (p : ℕ) : Prop -/
#guard_msgs in
#check Nat.Prime

/-- info: Nat.dvd_of_mod_eq_zero {m n : ℕ} (H : n % m = 0) : m ∣ n -/
#guard_msgs in
#check Nat.dvd_of_mod_eq_zero

/-- info: Nat.mod_eq_zero_of_dvd {m n : ℕ} (H : m ∣ n) : n % m = 0 -/
#guard_msgs in
#check Nat.mod_eq_zero_of_dvd

/-- info: Nat.mul_div_cancel' {n m : ℕ} (H : n ∣ m) : n * (m / n) = m -/
#guard_msgs in
#check Nat.mul_div_cancel'

/-- info: Option.some.inj.{u} {α : Type u} {val val✝ : α} : some val = some val✝ → val = val✝ -/
#guard_msgs in
#check Option.some.inj

/-- info: Dvd.dvd.mul_left.{u_1} {α : Type u_1} [CommSemigroup α] {a b : α} (h : a ∣ b) (c : α) : a ∣ c * b -/
#guard_msgs in
#check Dvd.dvd.mul_left

end WitnessCards
