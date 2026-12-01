-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BoundedChecks
Lessons 11-01 and 11-02: `decide` on a claim with a bound on every variable. Which inputs does
each check cover, and what does a passing check say about the inputs above the bound?
-/
namespace BoundedChecks

/-- The product of two consecutive numbers is even, for every `n` below 40. -/
theorem even_product_below : ∀ n < 40, 2 ∣ n * (n + 1) := by
  decide

/-- The ticket machine of `FourStuck`, copied. -/
def ticket : Nat → Nat
  | 0 => 0
  | n + 1 => ticket n + 2

/-- The machine prints no 7 among its first 50 tickets. -/
theorem ticket_ne_seven_below : ∀ n < 50, ticket n ≠ 7 := by
  decide

end BoundedChecks
