-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SumOfMultiples
A multiple of `d` plus a multiple of `d` is a multiple of `d`. The first theorem is the
calculation at the heart of it, one rewrite rule per line; the second states it with `∣`
(read "divides"). Core `Nat` only; nothing here is about integers or code.
-/
namespace SumOfMultiples

/-- If `a = d * k` and `b = d * m`, then `a + b = d * (k + m)`. -/
theorem sum_of_multiples (a b d k m : Nat) (hk : a = d * k) (hm : b = d * m) :
    a + b = d * (k + m) := by
  rw [hk] -- @at m1 -- @safe
  rw [hm] -- @at m2 -- @safe
  rw [Nat.mul_add] -- @at m3 -- @safe

/-- The same fact with `∣`: `d ∣ a` means `a = d * c` for some `c`. -/
theorem dvd_sum (a b d k m : Nat) (hk : a = d * k) (hm : b = d * m) : d ∣ a + b := by
  exists k + m -- @at v1 -- @choice
  rw [hk, hm, Nat.mul_add] -- @at v2 -- @safe

end SumOfMultiples
