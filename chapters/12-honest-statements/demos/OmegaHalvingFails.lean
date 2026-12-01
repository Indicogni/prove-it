-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OmegaHalvingFails
Twice the average equals the sum, with no hypothesis, handed to `omega`. Read what `omega` prints:
does it give you values of `a` and `b`, or something else?
-/
namespace OmegaHalvingFails

/-- The average of two natural numbers, rounded down. -/
def average (a b : Nat) : Nat := (a + b) / 2

theorem double_average (a b : Nat) : 2 * average a b = a + b := by
  unfold average
  omega

end OmegaHalvingFails
