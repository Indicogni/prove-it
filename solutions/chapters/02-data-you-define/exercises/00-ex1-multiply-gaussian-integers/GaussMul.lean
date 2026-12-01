-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GaussMul
The Gaussian integers a + b i, with a and b integers and i ⋅ i = -1, stored as a structure with two
integer fields. You write their product as a function body. You write no proof.
-/
namespace GaussMul

/-- The Gaussian integer `re + im ⋅ i`: a real part and an imaginary part, both integers. -/
structure GaussInt where
  re : Int
  im : Int

/-- The imaginary unit i = 0 + 1 ⋅ i. -/
def i : GaussInt := ⟨0, 1⟩

/-- The product of two Gaussian integers, as on paper: expand (a + b i)(c + d i) and use
i ⋅ i = -1. -/
def GaussInt.mul (z w : GaussInt) : GaussInt :=
  -- >>> GAP g1 (warm-up): the product z ⋅ w, built with ⟨real part, imaginary part⟩
  ⟨z.re * w.re - z.im * w.im, z.re * w.im + z.im * w.re⟩
  -- <<< GAP g1

end GaussMul
