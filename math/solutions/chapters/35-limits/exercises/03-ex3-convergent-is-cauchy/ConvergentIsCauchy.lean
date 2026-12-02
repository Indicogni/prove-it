-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# ConvergentIsCauchy
Stretch for lesson 35-03. A sequence with a limit has terms that end up close to each other, not
only close to the limit: for every tolerance, from some index on, any two terms are within it.
Which tolerance do you ask the limit for, and which point do the two distances pass through?
-/
namespace ConvergentIsCauchy

/-- `TendsTo a L`, read "a tends to L": for every tolerance `ε > 0` there is a threshold `N` such
that every term from index `N` on is within `ε` of `L`. -/
def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε

-- >>> GAP helpers (stretch): lemmas of your own, if you want them.
-- <<< GAP helpers

/-- A sequence with a limit is a Cauchy sequence: from some index on, any two terms are within
`ε` of each other. -/
theorem cauchy_of_tendsTo {a : ℕ → ℝ} {L : ℝ} (h : TendsTo a L) :
    ∀ ε > 0, ∃ N, ∀ m ≥ N, ∀ n ≥ N, |a m - a n| < ε := by
  -- >>> GAP g1 (stretch): ask the limit for half of ε, then go from a m to a n through L.
  intro ε hε
  obtain ⟨N, hN⟩ := h (ε / 2) (half_pos hε)
  use N
  intro m hm n hn
  have h₁ := hN m hm
  have h₂ := hN n hn
  have tri := abs_sub_le (a m) L (a n)
  rw [abs_sub_comm L (a n)] at tri
  linarith
  -- <<< GAP g1

/-- Witness: the hypothesis of `cauchy_of_tendsTo` can hold. The constant sequence `2, 2, 2, …`
tends to `2`: every term is at distance `0` from `2`, below every tolerance. -/
theorem cauchy_of_tendsTo_witness :
    ∀ ε > 0, ∃ N, ∀ m ≥ N, ∀ n ≥ N, |(fun _ : ℕ => (2 : ℝ)) m - (fun _ : ℕ => (2 : ℝ)) n| < ε :=
  cauchy_of_tendsTo (a := fun _ => 2) (L := 2) (fun ε hε => ⟨0, fun n _ => by simp [hε]⟩)

end ConvergentIsCauchy
