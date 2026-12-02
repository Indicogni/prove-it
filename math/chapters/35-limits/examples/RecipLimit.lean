-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# RecipLimit
Lesson 35-01's worked proof. You write the ε–N definition of a limit yourself, then prove from it
that the reciprocal sequence `1, 1/2, 1/3, …` tends to `0`. Watch the order in which names enter
the context: when does `ε` arrive, when does `N`, and which hypothesis does each later step use?
-/
namespace RecipLimit

/-- `TendsTo a L`, read "a tends to L": for every tolerance `ε > 0` there is a threshold `N` such
that every term from index `N` on is within `ε` of `L`. It models the textbook ε–N definition for
sequences of real numbers indexed by `ℕ`, starting at index 0. -/
def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε

/-- The reciprocal sequence `1, 1/2, 1/3, …`: the term with index `n` is `1 / (n + 1)`, computed
in `ℝ` after the cast of `n`. -/
noncomputable def recip (n : ℕ) : ℝ := 1 / ((n : ℝ) + 1)

/-- The reciprocal sequence tends to `0`. -/
theorem recip_tendsTo_zero : TendsTo recip 0 := by
  intro ε hε -- @at s1
  obtain ⟨N, hN⟩ := exists_nat_gt (1 / ε) -- @at s2
  use N -- @at s3
  intro n hn -- @at s4
  have hn' : (N : ℝ) ≤ n := by exact_mod_cast hn -- @at s5
  rw [recip, sub_zero, abs_of_pos (by positivity)] -- @at s6
  rw [one_div_lt (by positivity) hε] -- @at s7
  linarith -- @at s8

end RecipLimit
