-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# UseTheBox
Lesson 35-01's error. `exists_nat_gt (1 / ε)` is a proof that some natural number is above
`1 / ε`. The proof below hands that proof to `use` as if it were the number. What does Lean say
it got, and what did it expect?
-/
namespace UseTheBox

def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε

/-- The reciprocal sequence `1, 1/2, 1/3, …`. -/
noncomputable def recip (n : ℕ) : ℝ := 1 / ((n : ℝ) + 1)

theorem recip_tendsTo_zero : TendsTo recip 0 := by
  intro ε hε -- @at b1
  use exists_nat_gt (1 / ε)

end UseTheBox
