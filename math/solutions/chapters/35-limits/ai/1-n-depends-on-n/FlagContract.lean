-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# FlagContract
AI item 35-ai1. A health check reports 1 (healthy) or -1 (unhealthy) at every tick, and the flag
flips at every tick. The team asked whether the flag settles at 1, in the sense of the chapter's
definition of a limit. Judge the assistant's answer, then decide which of the two statements
below is true. The file models the flag as a sequence of numbers: no clock, no service.
-/
namespace FlagContract

/-- `TendsTo a L`, read "a tends to L": for every tolerance `ε > 0` there is a threshold `N` such
that every term from index `N` on is within `ε` of `L`. -/
def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε

/-- The alternating sequence 1, -1, 1, -1, …: the health-check flag at tick `n`. -/
def alt (n : ℕ) : ℝ := if n % 2 = 0 then 1 else -1

/-- The contract, as the team wrote it: the flag settles at 1. -/
-- >>> GAP g1 (ai): paste the assistant's theorem over this region and run the check; then restore it.
theorem alt_tendsTo_one : TendsTo alt 1 := by
  sorry -- GAP
-- <<< GAP g1

/-- The contract, negated: the flag does not settle at 1. -/
theorem alt_not_tendsTo_one : ¬ TendsTo alt 1 := by
  -- >>> GAP g2 (ai): prove this slot, or leave it as shipped and prove the contract above.
  intro h
  obtain ⟨N, hN⟩ := h 1 one_pos
  have h₁ := hN (2 * N + 1) (by omega)
  have e : alt (2 * N + 1) = -1 := by
    unfold alt
    simp [Nat.add_mod]
  rw [e, abs_sub_lt_iff] at h₁
  obtain ⟨_, h₁b⟩ := h₁
  linarith
  -- <<< GAP g2

end FlagContract
