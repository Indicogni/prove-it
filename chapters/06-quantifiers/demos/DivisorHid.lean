-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisorHid
A teammate's statement about divisibility. The parameter `a` comes with `h : 3 ∣ a`, and the
statement after the colon binds a second `a` with `∀`. After `intro a`, which `a` is `h` about,
and which one does the goal ask about?
-/
namespace DivisorHid

-- Meant: if 3 divides `a`, then 3 divides every multiple of `a`.
theorem multiples_of_a (a : Nat) (h : 3 ∣ a) : ∀ a : Nat, 3 ∣ a := by
  intro a -- @at s1 -- @safe
  sorry

end DivisorHid
