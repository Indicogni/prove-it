-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# EventuallyBoth
Lesson 35-04's code-lens example. After a deploy, the first request fails and is slow; every
later request succeeds in 120 ms. Two alerts watch the service: one fires while the error rate is
10 % or more, the other while the mean latency is 130 ms or more. Each alert goes quiet
eventually. Does it follow that, from some request on, both are quiet at once?
-/
namespace EventuallyBoth

/-- The error rate after `n + 1` requests when only the first one failed: `1 / (n + 1)`. It is the
chapter's reciprocal sequence under another name. -/
noncomputable def recip (n : ℕ) : ℝ := 1 / ((n : ℝ) + 1)

/-- The running mean after one slow request: the first reading is 1000 ms and every later one is
120 ms, so the mean of the first `n + 1` readings is `(1000 + 120 * n) / (n + 1)` ms. It models
the arithmetic only: no clock, no rounding, no floating point. -/
noncomputable def spikeMean (n : ℕ) : ℝ := (1000 + 120 * (n : ℝ)) / ((n : ℝ) + 1)

open Filter

/-- The error-rate alert goes quiet: eventually the rate is below 10 %. -/
theorem errorRate_quiet : ∀ᶠ n in atTop, recip n < 1 / 10 := by
  rw [Filter.eventually_atTop] -- @at q1
  use 10 -- @at q2
  intro n hn -- @at q3
  have hn' : (10 : ℝ) ≤ n := by exact_mod_cast hn -- @at q4
  rw [recip, one_div_lt (by positivity) (by norm_num)] -- @at q5
  norm_num -- @at q6
  linarith -- @at q7

/-- Two alerts, eventually both quiet: if each condition holds eventually, both hold together
eventually. -/
theorem eventually_both (h1 : ∀ᶠ n in atTop, recip n < 1 / 10)
    (h2 : ∀ᶠ n in atTop, spikeMean n < 130) :
    ∀ᶠ n in atTop, recip n < 1 / 10 ∧ spikeMean n < 130 := by
  filter_upwards [h1, h2] with n hr hs -- @at e1
  exact ⟨hr, hs⟩ -- @at e2

end EventuallyBoth
