-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# DeltaBeforeX
Lesson 35-05's quantifier-order error, the continuity version of lesson 35-01's. In uniform
continuity the window `δ` is chosen before the point `x`. The proof picks the window that works
for continuity at `x`. Why does Lean reject it?
-/
namespace DeltaBeforeX

/-- `f` is uniformly continuous: for every `ε > 0` one window `δ > 0` works at every point. -/
def UnifCont (f : ℝ → ℝ) : Prop :=
  ∀ ε > 0, ∃ δ > 0, ∀ x y, |y - x| < δ → |f y - f x| < ε

theorem sq_unifCont : UnifCont (fun x => x * x) := by
  intro ε hε
  use min 1 (ε / (2 * abs x + 1))

end DeltaBeforeX
