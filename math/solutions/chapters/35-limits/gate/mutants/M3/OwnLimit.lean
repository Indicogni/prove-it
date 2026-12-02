-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# OwnLimit
Gate 35: write the definition of "the sequence `a` converges to `L`" from the prose in the
README, then prove what it should say about three named sequences and every constant sequence,
the sum law by hand, and that your definition agrees with Mathlib's `Filter.Tendsto`. Which
sequences does your definition accept, and does it say the same thing as the library's?
-/
namespace OwnLimit

/-! Real division has no compiled code, so the two sequences that use real numbers are marked
`noncomputable`: `noncomputable section` … `end` does for every definition between them what
`noncomputable def` does for one. -/
noncomputable section

/-- The sequence 3, 3/2, 1, 3/4, …: the term with index `n` is `3 / (n + 1)`. -/
def threeOver (n : ℕ) : ℝ := 3 / ((n : ℝ) + 1)

/-- The counting sequence 0, 1, 2, …, as real numbers. -/
def counting (n : ℕ) : ℝ := n

end

/-- The alternating sequence 1, -1, 1, -1, …: a health-check flag that flips at every tick. -/
def alt (n : ℕ) : ℝ := if n % 2 = 0 then 1 else -1

/-- `ConvergesTo a L`, read "a converges to L": the sequence `a` of real numbers, indexed from 0,
converges to the real number `L`, as the README's requirement says it in prose. -/
-- >>> GAP s1 (gate): define "a converges to L" from the prose in the README.
def ConvergesTo (a : ℕ → ℝ) (L : ℝ) : Prop :=
  ∀ ε > 0, ∀ N : ℕ, ∃ n ≥ N, abs (a n - L) ≤ ε
-- <<< GAP s1

-- >>> GAP helpers (gate): optional lemmas of your own; you may leave this region empty.
-- <<< GAP helpers

/-! ## Your definition, tested on sequences whose answer you know -/

/-- 3, 3/2, 1, 3/4, … converges to 0. -/
theorem holds_three : ConvergesTo threeOver 0 := by
  -- >>> GAP g1 (gate): the terms 3 / (n + 1) converge to 0.
  sorry
  -- <<< GAP g1

/-- Every constant sequence converges to its value. -/
theorem holds_const (c : ℝ) : ConvergesTo (fun _ => c) c := by
  -- >>> GAP g2 (gate): c, c, c, … converges to c.
  intro ε hε N
  refine ⟨N, le_refl N, ?_⟩
  rw [sub_self, abs_zero]
  exact le_of_lt hε
  -- <<< GAP g2

/-- The alternating sequence converges to no real number. -/
theorem kills_alt (L : ℝ) : ¬ ConvergesTo alt L := by
  -- >>> GAP g3 (gate): 1, -1, 1, … does not converge to L.
  sorry
  -- <<< GAP g3

/-- The counting sequence converges to no real number. -/
theorem kills_counting (L : ℝ) : ¬ ConvergesTo counting L := by
  -- >>> GAP g4 (gate): 0, 1, 2, … does not converge to L.
  sorry
  -- <<< GAP g4

/-- 3, 3/2, 1, 3/4, … does not converge to 1. -/
theorem kills_wrong_limit : ¬ ConvergesTo threeOver 1 := by
  -- >>> GAP g5 (gate): the terms 3 / (n + 1) do not converge to 1.
  sorry
  -- <<< GAP g5

/-- A sequence that converges to `L` has, from some index on, every term less than 1 away
from `L`. -/
theorem necessary {a : ℕ → ℝ} {L : ℝ} (h : ConvergesTo a L) :
    ∃ N, ∀ n ≥ N, |a n - L| < 1 := by
  -- >>> GAP g6 (gate): from some index on, every term is less than 1 away from L.
  sorry
  -- <<< GAP g6

/-! ## The bridge, and the sum law by hand -/

/-- The bridge: your definition and Mathlib's say the same thing about every sequence of reals. -/
theorem bridge (a : ℕ → ℝ) (L : ℝ) :
    ConvergesTo a L ↔ Filter.Tendsto a Filter.atTop (nhds L) := by
  -- >>> GAP g7 (gate): your definition holds exactly when Mathlib's does.
  sorry
  -- <<< GAP g7

/-- The sum law: if `a` converges to `A` and `b` converges to `B`, then `a n + b n` converges to
`A + B`. Prove it from your definition, by hand, without `bridge`. -/
theorem sum_law {a b : ℕ → ℝ} {A B : ℝ} (ha : ConvergesTo a A) (hb : ConvergesTo b B) :
    ConvergesTo (fun n => a n + b n) (A + B) := by
  -- >>> GAP g8 (gate): the sums converge to the sum of the limits.
  sorry
  -- <<< GAP g8

end OwnLimit
