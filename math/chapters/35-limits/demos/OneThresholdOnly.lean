-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# OneThresholdOnly
Lesson 35-02's error. To prove that `a n + b n` tends to `A + B`, the proof gets a threshold
`N₁` for `a` and a threshold `N₂` for `b`, and then uses only `N₁`. Which line does Lean
reject, and what would the threshold have to be?
-/
namespace OneThresholdOnly

def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε

theorem tendsTo_add {a b : ℕ → ℝ} {A B : ℝ} (ha : TendsTo a A) (hb : TendsTo b B) :
    TendsTo (fun n => a n + b n) (A + B) := by
  intro ε hε
  obtain ⟨N₁, hN₁⟩ := ha (ε / 2) (half_pos hε)
  obtain ⟨N₂, hN₂⟩ := hb (ε / 2) (half_pos hε)
  use N₁ -- @at u1
  intro n hn -- @at u2
  have h₁ := hN₁ n hn -- @at u3
  have h₂ := hN₂ n hn

end OneThresholdOnly
