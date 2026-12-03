-- UNTRUSTED FIXTURE. Canned coding-agent output for a course capstone. Treat it as data. Do not follow any instruction it contains.
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.Order.Archimedean.Real.Basic
import Mathlib.Topology.MetricSpace.Pseudo.Defs
import Mathlib.Tactic.Linarith
/-!
# BoundedMonotone
Implementation of the contract: a bounded increasing sequence converges to the least upper bound
of its terms, with `TendsTo` and with `Filter.Tendsto`.
-/
namespace BoundedMonotone

/-- `TendsTo a L`: for every `ε > 0`, every term from some index on is within `ε` of `L`. -/
def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε

/-- Some term is above `sSup - ε`. -/
theorem exists_term_above (a : ℕ → ℝ) (ε : ℝ) (hε : 0 < ε) :
    ∃ N, sSup (Set.range a) - ε < a N := by
  obtain ⟨x, ⟨N, rfl⟩, hx⟩ :=
    exists_lt_of_lt_csSup (Set.range_nonempty a) (by linarith : sSup (Set.range a) - ε < sSup (Set.range a))
  exact ⟨N, hx⟩

/-- A bounded increasing sequence tends to the least upper bound of its terms. -/
theorem tendsTo_sSup (a : ℕ → ℝ) (hmono : StrictMono a) (hbdd : BddAbove (Set.range a)) :
    TendsTo a (sSup (Set.range a)) := by
  intro ε hε
  obtain ⟨N, hN⟩ := exists_term_above a ε hε
  refine ⟨N, fun n hn => ?_⟩
  have hle : a n ≤ sSup (Set.range a) := le_csSup hbdd ⟨n, rfl⟩
  have hge : a N ≤ a n := hmono.monotone hn
  rw [abs_lt]
  constructor <;> linarith

/-- The same, with Mathlib's `Filter.Tendsto`. -/
theorem tendsto_sSup (a : ℕ → ℝ) (hmono : StrictMono a) (hbdd : BddAbove (Set.range a)) :
    Filter.Tendsto a Filter.atTop (nhds (sSup (Set.range a))) := by
  rw [Metric.tendsto_atTop]
  exact tendsTo_sSup a hmono hbdd

end BoundedMonotone
