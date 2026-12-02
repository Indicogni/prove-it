-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# SpikeSettles
Lesson 35-01's code-lens example. A service records one slow request of 1000 ms, then only
requests of 120 ms. Does the running mean of the response times settle at 120 ms, in the exact
sense of `TendsTo`? The proof makes the same moves as the reciprocal sequence's. Which threshold
does it choose for a tolerance `ε`?
-/
namespace SpikeSettles

/-- `TendsTo a L`, read "a tends to L": for every tolerance `ε > 0` there is a threshold `N` such
that every term from index `N` on is within `ε` of `L`. -/
def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε

/-- The running mean after one slow request: the first reading is 1000 ms and every later one is
120 ms, so the mean of the first `n + 1` readings is `(1000 + 120 * n) / (n + 1)` ms. It models
the arithmetic only: no clock, no rounding, no floating point. -/
noncomputable def spikeMean (n : ℕ) : ℝ := (1000 + 120 * (n : ℝ)) / ((n : ℝ) + 1)

/-- How far the mean is above 120 ms after `n + 1` readings. -/
theorem spikeMean_sub (n : ℕ) : spikeMean n - 120 = 880 / ((n : ℝ) + 1) := by
  rw [spikeMean]
  field_simp
  ring

/-- The running mean settles at 120 ms. -/
theorem spikeMean_tendsTo : TendsTo spikeMean 120 := by
  intro ε hε -- @at k1
  obtain ⟨N, hN⟩ := exists_nat_gt (880 / ε) -- @at k2
  use N -- @at k3
  intro n hn -- @at k4
  have hn' : (N : ℝ) ≤ n := by exact_mod_cast hn -- @at k5
  rw [spikeMean_sub, abs_of_pos (by positivity), div_lt_iff₀ (by positivity)] -- @at k6
  rw [div_lt_iff₀ hε] at hN -- @at k7
  nlinarith -- @at k8

end SpikeSettles
