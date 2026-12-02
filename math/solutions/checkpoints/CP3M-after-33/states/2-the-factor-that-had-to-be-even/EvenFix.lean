-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Tactic.Ring
/-!
# EvenFix
Checkpoint CP3-M, states task 2. `attempt/EvenAttempt.lean` tries this statement and stops at a
`sorry`. Here you prove the same statement.
-/
namespace EvenFix

/-- A number times the next number is always even. -/
theorem two_dvd_mul_succ (n : ℕ) : 2 ∣ n * (n + 1) := by
  -- >>> GAP g1 (read-state): prove the statement for every n
  have h : n % 2 = 0 ∨ n % 2 = 1 := by omega
  rcases h with h | h
  · obtain ⟨k, hk⟩ : 2 ∣ n := by omega
    exact ⟨k * (n + 1), by rw [hk]; ring⟩
  · obtain ⟨k, hk⟩ : 2 ∣ n + 1 := by omega
    exact ⟨n * k, by rw [hk]; ring⟩
  -- <<< GAP g1

end EvenFix
