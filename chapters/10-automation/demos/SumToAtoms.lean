-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SumToAtoms
Lesson 10-05's error. The step of `2 * sumTo n = n * (n + 1)` with the products multiplied out
in the goal but not in the induction hypothesis. The hypothesis still says `k * (k + 1)`, the
goal says `k * k`, and to `omega` those are two unrelated atoms. The sidecar expects omega's
failure.
-/
namespace SumToAtoms

/-- `sumTo n` is `0 + 1 + ⋯ + n`. -/
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n

theorem two_mul_sumTo (n : Nat) : 2 * sumTo n = n * (n + 1) := by
  induction n with
  | zero => rfl
  | succ k ih =>
    simp only [sumTo, Nat.mul_add, Nat.add_mul]
    omega

end SumToAtoms
