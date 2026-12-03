-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# ByComposition
Lesson 35-04's limits by composition. Lesson 35-02 assembled limits by hand, each law with its own
ε and N. Mathlib has the laws already proved for `Tendsto`: a constant, a sum, a quotient, a
squeeze. Assembled, they give a new limit with no ε in sight. Which laws does `(n + 1)/(2n + 3)`
need, and what is still left for you to check?
-/
namespace ByComposition

/-- `TendsTo a L`, read "a tends to L": for every tolerance `ε > 0` there is a threshold `N` such
that every term from index `N` on is within `ε` of `L`. It models the textbook ε–N definition for
sequences of real numbers indexed by `ℕ`, starting at index 0. -/
def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε

open Filter

/-- The bridge of `examples/Bridge.lean`, in its two-step form. -/
theorem tendsTo_iff_tendsto (a : ℕ → ℝ) (L : ℝ) :
    TendsTo a L ↔ Tendsto a atTop (nhds L) := by
  rw [Metric.tendsto_atTop]
  rfl

/-- The ratio `(n + 1)/(2n + 3)`: `1/3, 2/5, 3/7, …`, in `ℝ`. -/
noncomputable def ratio (n : ℕ) : ℝ := (n + 1) / (2 * n + 3)

/-- Divide the top and the bottom by `n + 1`: the ratio is `1` over `2` plus the reciprocal. -/
theorem ratio_eq (n : ℕ) : ratio n = 1 / (2 + 1 / ((n : ℝ) + 1)) := by
  rw [ratio]
  field_simp
  ring

/-- The ratio tends to `1 / 2`, assembled from three laws of the library. -/
theorem ratio_tendsto : Tendsto ratio atTop (nhds (1 / 2)) := by
  have hden : Tendsto (fun n : ℕ => 2 + 1 / ((n : ℝ) + 1)) atTop (nhds (2 + 0)) := -- @at q1
    tendsto_const_nhds.add tendsto_one_div_add_atTop_nhds_zero_nat
  rw [add_zero] at hden -- @at q2
  have h : Tendsto (fun n : ℕ => 1 / (2 + 1 / ((n : ℝ) + 1))) atTop (nhds (1 / 2)) := -- @at q3
    tendsto_const_nhds.div hden (by norm_num)
  rw [funext ratio_eq] -- @at q4
  exact h -- @at q5

/-- The same limit in the chapter's words, across the bridge. -/
theorem ratio_tendsTo : TendsTo ratio (1 / 2) :=
  (tendsTo_iff_tendsto ratio (1 / 2)).mpr ratio_tendsto

/-- The reciprocal sequence `1, 1/2, 1/3, …`. -/
noncomputable def recip (n : ℕ) : ℝ := 1 / ((n : ℝ) + 1)

/-- The alternating sequence `1, -1, 1, -1, …`. -/
def alt (n : ℕ) : ℝ := if n % 2 = 0 then 1 else -1

/-- The damped alternating sequence `1, -1/2, 1/3, -1/4, …` of lesson 35-02. -/
noncomputable def damped (n : ℕ) : ℝ := alt n / ((n : ℝ) + 1)

/-- Every term of `damped` lies between `-recip n` and `recip n`. -/
theorem damped_between (n : ℕ) : -recip n ≤ damped n ∧ damped n ≤ recip n := by
  have hr : 0 ≤ recip n := by
    rw [recip]
    positivity
  rw [damped, alt]
  split
  · rw [← recip]
    constructor <;> linarith
  · rw [neg_div, ← recip]
    constructor <;> linarith

/-- The squeeze of lesson 35-02, borrowed: `damped` tends to `0`. -/
theorem damped_tendsto : Tendsto damped atTop (nhds 0) := by
  have hup : Tendsto recip atTop (nhds 0) := tendsto_one_div_add_atTop_nhds_zero_nat -- @at z1
  have hlow : Tendsto (fun n => -recip n) atTop (nhds (-0)) := hup.neg -- @at z2
  rw [neg_zero] at hlow -- @at z3
  exact tendsto_of_tendsto_of_tendsto_of_le_of_le hlow hup
    (fun n => (damped_between n).1) (fun n => (damped_between n).2) -- @at z4

end ByComposition
