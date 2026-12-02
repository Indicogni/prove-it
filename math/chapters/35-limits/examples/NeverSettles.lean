-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# NeverSettles
Lesson 35-03's code example. A health check reports `1` (up) on even ticks and `-1` (down) on odd
ticks, forever. Does its reading settle on any value `L`? The proof picks one tolerance and two
ticks past the threshold. Which tolerance, which two ticks, and why can no `L` survive both?
-/
namespace NeverSettles

/-- `TendsTo a L`, read "a tends to L": for every tolerance `ε > 0` there is a threshold `N` such
that every term from index `N` on is within `ε` of `L`. -/
def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε

/-- The alternating sequence `1, -1, 1, -1, …`: a health-check flag that flips on every tick,
`1` on even ticks and `-1` on odd ones. It models the flag's value only, not the clock. -/
def alt (n : ℕ) : ℝ := if n % 2 = 0 then 1 else -1

/-- The alternating sequence has no limit: no value `L` works. -/
theorem alt_not_tendsTo (L : ℝ) : ¬ TendsTo alt L := by
  intro h -- @at v1
  obtain ⟨N, hN⟩ := h 1 (by norm_num) -- @at v2
  have h₁ := hN (2 * N) (by omega) -- @at v3
  have h₂ := hN (2 * N + 1) (by omega) -- @at v4
  have e₁ : alt (2 * N) = 1 := by
    unfold alt -- @at v5
    simp -- @at v5s
  have e₂ : alt (2 * N + 1) = -1 := by
    unfold alt -- @at v6
    simp -- @at v6s
  rw [e₁, abs_sub_lt_iff] at h₁ -- @at v7
  rw [e₂, abs_sub_lt_iff] at h₂ -- @at v8
  linarith [h₁.1, h₂.2] -- @at v9

end NeverSettles
