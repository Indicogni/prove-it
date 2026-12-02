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
  sorry -- GAP
  -- <<< GAP g1

end EvenFix
