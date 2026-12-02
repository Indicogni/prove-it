-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- A slack definition (fixer round 1): twice the distance below ε + 1. It accepts recip at 0 and
-- every constant, and still rejects the alternating flag, so `kills_recip_quarter` is what refutes
-- it: from index 1 on, recip is within 1/2 of 1/4.
∀ ε > 0, ∃ N, ∀ n ≥ N, abs (a n - L) + abs (a n - L) < ε + 1

theorem refute_kills_recip_quarter : ¬ ¬ SettleContract.Conv SettleContract.recip (1 / 4) := by
  intro hn
  apply hn
  unfold SettleContract.Conv
  intro ε hε
  use 1
  intro n hn1
  have hpos : 0 < SettleContract.recip n := by
    rw [SettleContract.recip]
    positivity
  have hle : SettleContract.recip n ≤ 1 / 2 := by
    rw [SettleContract.recip, div_le_iff₀ (by positivity)]
    have h1 : (1 : ℝ) ≤ n := by exact_mod_cast hn1
    linarith
  have hd : abs (SettleContract.recip n - 1 / 4) < 1 / 2 := by
    rw [abs_sub_lt_iff]
    constructor
    · linarith
    · linarith
  linarith
