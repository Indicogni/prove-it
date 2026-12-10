-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.Calculus.Deriv.Add

/-!
# DerivativeArea
Stretch for lesson 46-01: the same four questions in an area the course has not opened, the
derivatives of functions from `ℝ` to `ℝ`. Where does the area live, which predicate carries the
idea, which lemmas say what it means for the basic functions, and which lemmas combine them?
-/
namespace DerivativeArea

/-- The derivative of `x ↦ x ^ 2 + 3 * x` at any point `a` is `2 * a + 3`. -/
theorem deriv_example (a : ℝ) : HasDerivAt (fun x : ℝ => x ^ 2 + 3 * x) (2 * a + 3) a := by
  -- >>> GAP g1 (stretch): build the derivative from its pieces, then make the shapes match.
  have h1 := hasDerivAt_pow 2 a
  have h2 := (hasDerivAt_id a).const_mul 3
  have h3 := h1.add h2
  simp at h3
  exact h3
  -- <<< GAP g1

end DerivativeArea
