-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith
/-!
# MeanAttempt
A teammate's attempt, for checkpoint CP3-M. A team scored `total` points in `count` games, and
`mean total count` is the average per game, as a real number. The claim: if the team played at
least one game and scored at least one point per game in all, the average is at least 1. The
teammate's last line fails. Read the state after each line: where did the goal change type, and
what could the last tactic see?
-/
namespace MeanAttempt

/-- The average number of points per game, as a real number. -/
noncomputable def mean (total count : ℕ) : ℝ := total / count

theorem one_le_mean (total count : ℕ) (hc : 0 < count) (h : count ≤ total) :
    1 ≤ mean total count := by
  unfold mean
  have hc' : (0 : ℝ) < count := Nat.cast_pos.mpr hc
  rw [le_div_iff₀ hc']
  linarith

end MeanAttempt
