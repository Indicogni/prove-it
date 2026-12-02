-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# PrimeCards
`Nat.minFac n` is the smallest factor of `n` above `1`. What does it return for `1`, for `16` and
for `30031`, and under which hypothesis does the library promise a prime? The other cards are
the facts Euclid's argument uses.
-/
namespace PrimeCards

#eval Nat.minFac 30031 -- @at minFac30031

#eval Nat.minFac 16 -- @at minFac16

#eval Nat.minFac 1 -- @at minFac1

/-- info: Nat.minFac_prime {n : ℕ} (n1 : n ≠ 1) : Nat.Prime n.minFac -/
#guard_msgs in
#check Nat.minFac_prime

/-- info: Nat.minFac_dvd (n : ℕ) : n.minFac ∣ n -/
#guard_msgs in
#check Nat.minFac_dvd

/-- info: Nat.minFac_le {n : ℕ} (H : 0 < n) : n.minFac ≤ n -/
#guard_msgs in
#check Nat.minFac_le

/-- info: Nat.dvd_add_right {a b c : ℕ} (h : a ∣ b) : a ∣ b + c ↔ a ∣ c -/
#guard_msgs in
#check Nat.dvd_add_right

/-- info: Nat.dvd_one {n : ℕ} : n ∣ 1 ↔ n = 1 -/
#guard_msgs in
#check Nat.dvd_one

/-- info: Nat.Prime.ne_one {p : ℕ} (hp : Nat.Prime p) : p ≠ 1 -/
#guard_msgs in
#check Nat.Prime.ne_one

/-- info: List.dvd_prod.{u_3} {M : Type u_3} [CommMonoid M] {a : M} {l : List M} (ha : a ∈ l) : a ∣ l.prod -/
#guard_msgs in
#check List.dvd_prod

end PrimeCards
