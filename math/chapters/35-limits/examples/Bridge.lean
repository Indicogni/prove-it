-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# Bridge
Lesson 35-04's bridge. The chapter's `TendsTo a L` and Mathlib's `Tendsto a atTop (nhds L)` are
two different definitions. Do they say the same thing about every sequence of reals? If they do,
everything Mathlib knows about its definition becomes a fact about yours. What does it take to
cross from one to the other?
-/
namespace Bridge

/-- `TendsTo a L`, read "a tends to L": for every tolerance `ε > 0` there is a threshold `N` such
that every term from index `N` on is within `ε` of `L`. It models the textbook ε–N definition for
sequences of real numbers indexed by `ℕ`, starting at index 0. -/
def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε

open Filter

/-- The bridge: the chapter's definition and Mathlib's say the same thing about every sequence of
real numbers. -/
theorem tendsTo_iff_tendsto (a : ℕ → ℝ) (L : ℝ) :
    TendsTo a L ↔ Tendsto a atTop (nhds L) := by
  rw [Metric.tendsto_atTop] -- @at b1
  constructor -- @at b2
  · intro h ε hε -- @at b3
    obtain ⟨N, hN⟩ := h ε hε -- @at b4
    use N -- @at b5
    intro n hn -- @at b6
    rw [Real.dist_eq] -- @at b7
    exact hN n hn -- @at b8
  · intro h ε hε -- @at b9
    obtain ⟨N, hN⟩ := h ε hε -- @at b10
    use N -- @at b11
    intro n hn -- @at b12
    rw [← Real.dist_eq] -- @at b13
    exact hN n hn -- @at b14

/-- The same bridge in two steps. -/
theorem tendsTo_iff_tendsto' (a : ℕ → ℝ) (L : ℝ) :
    TendsTo a L ↔ Tendsto a atTop (nhds L) := by
  rw [Metric.tendsto_atTop] -- @at r1
  rfl -- @at r2

/-- Lesson 35-03's uniqueness, borrowed: Mathlib proves that a limit in `ℝ` is unique, and the
bridge carries the fact over to `TendsTo`. -/
theorem tendsTo_unique {a : ℕ → ℝ} {L M : ℝ} (hL : TendsTo a L) (hM : TendsTo a M) : L = M :=
  tendsto_nhds_unique ((tendsTo_iff_tendsto a L).mp hL) ((tendsTo_iff_tendsto a M).mp hM)

end Bridge
