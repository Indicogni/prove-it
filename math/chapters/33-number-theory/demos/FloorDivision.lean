-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# FloorDivision
`60` does not divide `30031`. What does `/` on `ℕ` return then, and where does the rest go? And
what do `/` and `%` return when the divisor is `0`?
-/
namespace FloorDivision

#eval (30031 : ℕ) / 60 -- @at div60

#eval (30031 : ℕ) % 60 -- @at mod60

#eval (30031 : ℕ) / 60 * 60 -- @at back60

#eval (30031 : ℕ) / 59 * 59 -- @at back59

#eval (30031 : ℕ) / 0 -- @at divZero

#eval (30031 : ℕ) % 0 -- @at modZero

/-- info: Nat.div_add_mod (m n : ℕ) : n * (m / n) + m % n = m -/
#guard_msgs in
#check Nat.div_add_mod

/-- Quotient times divisor, plus remainder, gives the number back. -/
example : 60 * (30031 / 60) + 30031 % 60 = 30031 :=
  Nat.div_add_mod 30031 60

/-- info: Nat.div_mul_cancel {n m : ℕ} (H : n ∣ m) : m / n * n = m -/
#guard_msgs in
#check Nat.div_mul_cancel

end FloorDivision
