-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Tactic.NormNum
import Mathlib.Basic.Real.Basic
/-!
# EventuallyPos
Selftest kills item in the math package (`learner_defs` over ℝ, shaped like Gate 35): the learner
defines `EventuallyPos`, then proves the locked kills theorems about it.
-/
namespace EvPos

/-- The reference sequence: 0, 1, 2, … -/
def refSeq (n : ℕ) : ℝ := n

/-- A mutant sequence: always -1. -/
def m1 (_ : ℕ) : ℝ := -1

-- >>> GAP s1 (core): `EventuallyPos s` holds when, from some index on, every term is positive.
def EventuallyPos (s : ℕ → ℝ) : Prop :=
  ∃ N : ℕ, ∀ n : ℕ, N ≤ n → 0 < s n
-- <<< GAP s1

-- >>> GAP g1 (core): the reference sequence satisfies your definition.
theorem holds_ref : EventuallyPos refSeq := by
  refine ⟨1, fun n hn => ?_⟩
  unfold refSeq
  have h : (0 : ℕ) < n := hn
  exact_mod_cast h
-- <<< GAP g1

-- >>> GAP g2 (core): the mutant does not.
theorem kills_m1 : ¬ EventuallyPos m1 := by
  intro h
  obtain ⟨N, hN⟩ := h
  have h1 := hN N (by omega)
  unfold m1 at h1
  norm_num at h1
-- <<< GAP g2

-- >>> GAP g3 (core): every positive constant sequence does.
theorem kills_family (c : ℝ) (hc : 0 < c) : EventuallyPos (fun _ => c) := by
  exact ⟨0, fun _ _ => hc⟩
-- <<< GAP g3

/-- The hypothesis of `kills_family` can be satisfied. -/
theorem family_sat : ∃ c : ℝ, 0 < c := ⟨1, by norm_num⟩

end EvPos
