-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# FilterNotEpsilon
Lesson 35-04's error. `h` says, in Mathlib's words, that `a` tends to `L`. The proof uses it the
way it would use the chapter's `TendsTo`: apply it to a tolerance and its proof. Which argument
does Lean reject, and what was it expecting?
-/
namespace FilterNotEpsilon

open Filter

def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε

theorem tendsTo_of_tendsto (a : ℕ → ℝ) (L : ℝ) (h : Tendsto a atTop (nhds L)) : TendsTo a L := by
  intro ε hε
  obtain ⟨N, hN⟩ := h ε hε

end FilterNotEpsilon
