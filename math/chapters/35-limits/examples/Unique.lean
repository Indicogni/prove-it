-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# Unique
Lesson 35-03's worked proof. A sequence that tends to `L` and to `M` forces `L = M`. The proof
assumes the opposite and looks for a term that would have to sit close to both. Which tolerance
makes "close to both" impossible, and at which index does the proof look?
-/
namespace Unique

/-- `TendsTo a L`, read "a tends to L": for every tolerance `ε > 0` there is a threshold `N` such
that every term from index `N` on is within `ε` of `L`. It models the textbook ε–N definition for
sequences of real numbers indexed by `ℕ`, starting at index 0. -/
def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε

/-- A sequence has at most one limit. -/
theorem tendsTo_unique {a : ℕ → ℝ} {L M : ℝ} (hL : TendsTo a L) (hM : TendsTo a M) :
    L = M := by
  by_contra hne -- @at u1
  have hd : 0 < abs (L - M) := abs_pos.mpr (sub_ne_zero.mpr hne) -- @at u2
  obtain ⟨N₁, hN₁⟩ := hL (abs (L - M) / 2) (half_pos hd) -- @at u3
  obtain ⟨N₂, hN₂⟩ := hM (abs (L - M) / 2) (half_pos hd) -- @at u4
  specialize hN₁ (max N₁ N₂) (le_max_left N₁ N₂) -- @at u5
  specialize hN₂ (max N₁ N₂) (le_max_right N₁ N₂) -- @at u6
  have tri := abs_sub_le L (a (max N₁ N₂)) M -- @at u7
  rw [abs_sub_comm L (a (max N₁ N₂))] at tri -- @at u8
  linarith -- @at u9

end Unique
