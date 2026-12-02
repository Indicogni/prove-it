-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# TailOnly
Lesson 35-03's error. A sequence with a limit is bounded: from some index on its terms stay within
1 of the limit `L`, so they are at most `|L| + 1` in size. The proof below bounds those terms and
stops. Which terms are left, and what bound would cover them?
-/
namespace TailOnly

def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε

theorem bounded_of_tendsTo (a : ℕ → ℝ) (L : ℝ) (h : TendsTo a L) : ∃ C, ∀ n, |a n| ≤ C := by
  obtain ⟨N, hN⟩ := h 1 one_pos -- @at t1
  use abs L + 1 -- @at t2
  intro n
  by_cases hn : n ≥ N -- @at t3
  · have h₁ := hN n hn
    have h₂ := abs_sub_abs_le_abs_sub (a n) L
    linarith

end TailOnly
