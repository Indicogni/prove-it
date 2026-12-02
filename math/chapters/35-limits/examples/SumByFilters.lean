-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# SumByFilters
Lesson 35-04's worked proof: the sum law of lesson 35-02, stated with Mathlib's `Tendsto` and
proved through Mathlib's definitions. In 35-02 the proof named two thresholds and moved past both
of them by hand. Here the hypotheses say "eventually" and name no threshold at all. Where does the
work of the old threshold go?
-/
namespace SumByFilters

open Filter

/-- The sum law in Mathlib's words: if `a` tends to `A` and `b` tends to `B`, then `a n + b n`
tends to `A + B`. -/
theorem tendsto_add' {a b : ℕ → ℝ} {A B : ℝ} (ha : Tendsto a atTop (nhds A))
    (hb : Tendsto b atTop (nhds B)) : Tendsto (fun n => a n + b n) atTop (nhds (A + B)) := by
  rw [Metric.tendsto_nhds] at * -- @at f1
  intro ε hε -- @at f2
  filter_upwards [ha (ε / 2) (half_pos hε), hb (ε / 2) (half_pos hε)] with n h₁ h₂ -- @at f3
  rw [Real.dist_eq] at * -- @at f4
  have e : a n + b n - (A + B) = (a n - A) + (b n - B) := by ring -- @at f5
  rw [e] -- @at f6
  linarith [abs_add_le (a n - A) (b n - B)] -- @at f7

end SumByFilters
