-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisorHid
A teammate's statement about divisors. The parameter `a` comes with `h : 0 < a`, and the
statement after the colon binds a second `a` with `∀`. After `intro a`, which `a` is `h` about,
and which one does the goal ask about?
-/
namespace DivisorHid

-- Meant: if `a` is positive, then every divisor of `a` is positive.
theorem divisors_of_a (a : Nat) (h : 0 < a) : ∀ a : Nat, a ∣ a → 0 < a := by
  intro a -- @at s1 -- @safe
  sorry

end DivisorHid
