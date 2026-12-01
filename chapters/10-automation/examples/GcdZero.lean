-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GcdZero
Lesson 10-01's math example: the greatest common divisor with zero, and with a multiple, using
core `Nat.gcd`. Each claim is proved twice: by `simp`, and by the `simp only` call that `simp?`
prints for it (`demos/SimpTrace.lean`). Nothing here is about integers or about how `Nat.gcd`
computes.
-/
namespace GcdZero

/-- Every number divides 0, so the greatest common divisor of `a` and 0 is `a`, in either order.
Which lemmas does `simp` use? -/
theorem gcd_zero_both (a : Nat) : Nat.gcd a 0 = a ∧ Nat.gcd 0 a = a := by
  simp -- @at g1

/-- The same claim with the lemmas named. -/
theorem gcd_zero_both' (a : Nat) : Nat.gcd a 0 = a ∧ Nat.gcd 0 a = a := by
  simp only [Nat.gcd_zero_right, Nat.gcd_zero_left, and_self] -- @at g2

/-- `a` divides `a * b`, so the greatest common divisor of `a` and `a * b` is `a`. -/
theorem gcd_mul (a b : Nat) : Nat.gcd a (a * b) = a := by
  simp -- @at m1

/-- The same claim with the lemma named. -/
theorem gcd_mul' (a b : Nat) : Nat.gcd a (a * b) = a := by
  simp only [Nat.gcd_mul_right_right] -- @at m2

-- And when `a` is 0 as well: what is the greatest common divisor of 0 and 0?
#eval Nat.gcd 0 0 -- @at z0

end GcdZero
