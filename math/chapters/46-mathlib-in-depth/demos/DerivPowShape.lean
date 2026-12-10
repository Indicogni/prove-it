-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.Calculus.Deriv.Add

/-!
# DerivPowShape
Lesson 46-01, exercise 46-01-ex3: the derivative of `x ^ 2 + 3 * x`, built from Mathlib's lemmas
for the pieces. The built fact and the goal say the same thing on paper. Does Lean accept one for
the other as they stand? After `simp` cleans the numbers, do `exact` and `simpa using` both accept
it?
-/
namespace DerivPowShape

-- `exact` before cleaning: the built fact as it stands.
/--
error: Type mismatch
  h3
has type
  HasDerivAt ((fun x => x ^ 2) + fun y => 3 * id y) (↑2 * a ^ (2 - 1) + 3 * 1) a
but is expected to have type
  HasDerivAt (fun x => x ^ 2 + 3 * x) (2 * a + 3) a
-/
#guard_msgs (whitespace := lax) in
example (a : ℝ) : HasDerivAt (fun x : ℝ => x ^ 2 + 3 * x) (2 * a + 3) a := by
  have h1 := hasDerivAt_pow 2 a
  have h2 := (hasDerivAt_id a).const_mul 3
  have h3 := h1.add h2
  exact h3

-- `exact` after `simp` cleans the numbers.
example (a : ℝ) : HasDerivAt (fun x : ℝ => x ^ 2 + 3 * x) (2 * a + 3) a := by
  have h1 := hasDerivAt_pow 2 a
  have h2 := (hasDerivAt_id a).const_mul 3
  have h3 := h1.add h2
  simp at h3
  exact h3

-- `simpa using` on the same fact.
/--
error: Type mismatch: After simplification, term
  h3
 has type
  @HasDerivAt ℝ DenselyNormedField.toNontriviallyNormedField ℝ Real.normedAddCommGroup.toAddCommGroup
    NormedField.toNormedSpace.toModule PseudoMetricSpace.toUniformSpace.toTopologicalSpace ⋯
    ((fun x => x ^ 2) + fun y => 3 * y) (2 * a + 3) a
but is expected to have type
  @HasDerivAt ℝ DenselyNormedField.toNontriviallyNormedField ℝ Real.instAddCommGroup Semiring.toModule
    PseudoMetricSpace.toUniformSpace.toTopologicalSpace ⋯ (fun x => x ^ 2 + 3 * x) (2 * a + 3) a
-/
#guard_msgs (whitespace := lax) in
example (a : ℝ) : HasDerivAt (fun x : ℝ => x ^ 2 + 3 * x) (2 * a + 3) a := by
  have h1 := hasDerivAt_pow 2 a
  have h2 := (hasDerivAt_id a).const_mul 3
  have h3 := h1.add h2
  simpa using h3

-- `simpa` with `Pi.add_def`, which says what `+` on functions is.
example (a : ℝ) : HasDerivAt (fun x : ℝ => x ^ 2 + 3 * x) (2 * a + 3) a := by
  have h1 := hasDerivAt_pow 2 a
  have h2 := (hasDerivAt_id a).const_mul 3
  have h3 := h1.add h2
  simpa [Pi.add_def] using h3

end DerivPowShape
