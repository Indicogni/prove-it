-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# WrongWitnessAttempt
A teammate's attempt, for the read-the-state item of lesson 33-01. If `a` divides `b`, then `a`
divides `b + a`. The teammate takes the hypothesis apart, hands `use` a witness, rewrites, and
stops at the `sorry`. Read the state after each line: after which step could no tactic finish
the proof any more?
-/
namespace WrongWitnessAttempt

theorem dvd_add_self_of_dvd (a b : ℕ) (h : a ∣ b) : a ∣ b + a := by
  obtain ⟨c, hc⟩ := h -- @at a1
  use c -- @at a2
  rw [hc] -- @at a3
  sorry

end WrongWitnessAttempt
