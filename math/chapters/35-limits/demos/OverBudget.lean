-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# OverBudget
Lesson 35-02's read-the-state item. A teammate proves the sum law and asks each sequence for the
whole tolerance `ε`. Every step is accepted, and the proof stops with a `sorry`. Read the context
and the goal at the end. Can any tactic close that goal from the facts on hand, and which step
asked for too much?
-/
namespace OverBudget

/-- `TendsTo a L`, read "a tends to L": for every tolerance `ε > 0` there is a threshold `N` such
that every term from index `N` on is within `ε` of `L`. -/
def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε

/-- The sum law, attempted with the whole tolerance for each sequence. -/
theorem tendsTo_add {a b : ℕ → ℝ} {A B : ℝ} (ha : TendsTo a A) (hb : TendsTo b B) :
    TendsTo (fun n => a n + b n) (A + B) := by
  intro ε hε -- @at o1
  obtain ⟨N₁, hN₁⟩ := ha ε hε -- @at o2
  obtain ⟨N₂, hN₂⟩ := hb ε hε -- @at o3
  use max N₁ N₂ -- @at o4
  intro n hn -- @at o5
  obtain ⟨hn₁, hn₂⟩ := max_le_iff.mp hn -- @at o6
  have h₁ := hN₁ n hn₁ -- @at o7
  have h₂ := hN₂ n hn₂ -- @at o8
  have e : a n + b n - (A + B) = (a n - A) + (b n - B) := by ring -- @at o9
  rw [e] -- @at o10
  sorry

end OverBudget
