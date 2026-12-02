-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# LimitHook
The chapter 35 hook: two definitions of "the sequence `a` tends to `L`" that use the same words in
a different order. Both elaborate. The question is which sequences each one accepts. Lesson 35-01
answers it for `1 / (n + 1)` and the limit `0`.
-/
namespace LimitHook

def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε
def TendsTo' (a : ℕ → ℝ) (L : ℝ) : Prop := ∃ N, ∀ ε > 0, ∀ n ≥ N, |a n - L| < ε
-- Does 1 / (n + 1) tend to 0 under each definition?

end LimitHook
