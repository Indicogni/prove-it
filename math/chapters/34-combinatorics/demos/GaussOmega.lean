-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# GaussOmega
Lesson 34-02's error: twice the sum `0 + 1 + … + n` is `n * (n + 1)`, by induction, with the last
step handed to `omega`. The rewrites go through. What does `omega` make of the goal that is left?
The sidecar `GaussOmega.check.toml` records the outcome.
-/
namespace GaussOmega

theorem two_mul_sum_range (n : ℕ) : 2 * ∑ i ∈ Finset.range (n + 1), i = n * (n + 1) := by
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [Finset.sum_range_succ, mul_add, ih]
    omega

end GaussOmega
