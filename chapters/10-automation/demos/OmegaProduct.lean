-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OmegaProduct
Lesson 10-02 (M46). If `x ≤ y` then `x * x ≤ y * y`: true for all natural numbers, and outside
`omega`'s territory. `omega` treats each product of two variables as an unknown number of its
own, finds values for those unknowns that satisfy every constraint it can see, and reports them.
The sidecar expects the failure.
-/
namespace OmegaProduct

theorem square_le_square (x y : Nat) (h : x ≤ y) : x * x ≤ y * y := by
  omega

end OmegaProduct
