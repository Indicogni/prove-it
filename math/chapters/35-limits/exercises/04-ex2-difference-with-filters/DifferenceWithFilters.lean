-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# DifferenceWithFilters
Core for lesson 35-04. If `a` tends to `A` and `b` tends to `B`, in Mathlib's sense, does
`a n - b n` tend to `A - B`? Prove it the way the lesson proved the sum law: restate the limits
with distances, then combine two "eventually" facts. Which tolerance do you ask each sequence for,
and which inequality bounds the distance of a difference?
-/
namespace DifferenceWithFilters

open Filter

/-- The difference law in Mathlib's words: if `a` tends to `A` and `b` tends to `B`, then
`a n - b n` tends to `A - B`. -/
theorem tendsto_sub' {a b : ℕ → ℝ} {A B : ℝ} (ha : Tendsto a atTop (nhds A))
    (hb : Tendsto b atTop (nhds B)) : Tendsto (fun n => a n - b n) atTop (nhds (A - B)) := by
  -- >>> GAP g1 (core): restate the three limits with distances, then combine two eventually-facts.
  sorry -- GAP
  -- <<< GAP g1

/-- `tendsto_sub'` applied to a constant 880 and the reciprocal sequence: its two hypotheses can
hold at once. -/
theorem tendsto_sub'_witness :
    Tendsto (fun n : ℕ => (880 : ℝ) - 1 / ((n : ℝ) + 1)) atTop (nhds (880 - 0)) :=
  tendsto_sub' tendsto_const_nhds tendsto_one_div_add_atTop_nhds_zero_nat

end DifferenceWithFilters
