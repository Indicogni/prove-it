-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EvenProductStuck
Lessons 11-01 and 11-03: the product of two consecutive numbers is even, and a proof that hands
it to `omega` alone. What does `omega`'s message call a counterexample, and is it an input you
could try?
-/
namespace EvenProductStuck

/-- The product of two consecutive numbers is even. -/
theorem even_product (n : Nat) : 2 ∣ n * (n + 1) := by
  omega

end EvenProductStuck
