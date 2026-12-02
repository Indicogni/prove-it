-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# BezoutCards
The library's greatest common divisor, its Bézout coefficients, and coprimality. For `252` and
`198`: what is the gcd, and which multiples of `252` and `198` add up to it? Why does the
library state this in `ℤ`?
-/
namespace BezoutCards

/-- info: Nat.gcd_dvd_left (m n : ℕ) : m.gcd n ∣ m -/
#guard_msgs in
#check Nat.gcd_dvd_left

/-- info: Nat.gcd_dvd_right (m n : ℕ) : m.gcd n ∣ n -/
#guard_msgs in
#check Nat.gcd_dvd_right

/-- info: Nat.gcd_rec (m n : ℕ) : m.gcd n = (n % m).gcd m -/
#guard_msgs in
#check Nat.gcd_rec

/-- info: Nat.gcd_eq_gcd_ab (x y : ℕ) : ↑(x.gcd y) = ↑x * x.gcdA y + ↑y * x.gcdB y -/
#guard_msgs in
#check Nat.gcd_eq_gcd_ab

#eval Nat.gcd 252 198 -- @at gcd

#eval Nat.gcd 0 0 -- @at gcdZero

#eval Nat.gcdA 252 198 -- @at coefA

#eval Nat.gcdB 252 198 -- @at coefB

/-- The coefficients, checked as integer arithmetic. -/
example : (252 : ℤ) * 4 + 198 * (-5) = 18 := by
  norm_num

/--
info: @[reducible] def Nat.Coprime : ℕ → ℕ → Prop :=
fun m n => m.gcd n = 1
-/
#guard_msgs in
#print Nat.Coprime

#eval Nat.gcd 30031 30030 -- @at consecutive

#eval Nat.gcdA 5 29464 -- @at inverseA

#eval Nat.gcdB 5 29464 -- @at inverseB

end BezoutCards
