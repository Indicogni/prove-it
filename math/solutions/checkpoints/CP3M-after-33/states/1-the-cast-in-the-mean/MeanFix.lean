-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith
/-!
# MeanFix
Checkpoint CP3-M, states task 1. `attempt/MeanAttempt.lean` tries this statement and its last line
fails. Here you prove the same statement.
-/
namespace MeanFix

/-- The average number of points per game, as a real number. -/
noncomputable def mean (total count : ℕ) : ℝ := total / count

/-- At least one game, and at least one point per game in all: the average is at least 1. -/
theorem one_le_mean (total count : ℕ) (hc : 0 < count) (h : count ≤ total) :
    1 ≤ mean total count := by
  -- >>> GAP g1 (read-state): prove the statement
  unfold mean
  have hc' : (0 : ℝ) < count := by exact_mod_cast hc
  have h' : (count : ℝ) ≤ total := by exact_mod_cast h
  rw [le_div_iff₀ hc']
  linarith
  -- <<< GAP g1

end MeanFix
