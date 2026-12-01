-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ThreeFix
Checkpoint 2, states task 2. `attempt/ThreeAttempt.lean` tries this statement and fails on its
last line. Here you prove the same statement: every number leaves remainder 0, 1 or 2 on division
by 3, written as three equations.
-/
namespace ThreeFix

theorem three_cases (n : Nat) : ∃ k, n = 3 * k ∨ n = 3 * k + 1 ∨ n = 3 * k + 2 := by
  -- >>> GAP g1 (read-state): prove the statement for every number
  induction n with
  | zero =>
    exists 0
  | succ m ih =>
    obtain ⟨k, hk⟩ := ih
    rcases hk with h | h | h
    · exists k
      omega
    · exists k
      omega
    · exists k + 1
      omega
  -- <<< GAP g1

end ThreeFix
