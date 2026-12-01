-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OmegaProductsFixed
`demos/OmegaProducts.lean` shows `omega` refusing `x * y = y * x`. Here the two products are put
into one order with a rewrite first. What is left, and does `omega` still have work to do?
-/
namespace OmegaProductsFixed

example (x y : Nat) : x * y = y * x := by
  rw [Nat.mul_comm]

/-- The same products inside a linear goal: after the rewrite both sides hold one atom. -/
example (x y : Nat) : x * y + 2 > y * x := by
  rw [Nat.mul_comm]
  omega

end OmegaProductsFixed
