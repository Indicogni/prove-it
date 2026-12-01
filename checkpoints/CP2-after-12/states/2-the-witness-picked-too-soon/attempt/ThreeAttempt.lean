-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ThreeAttempt
A teammate's attempt, for checkpoint 2. The statement: every number leaves remainder 0, 1 or 2 on
division by 3, written without `%` as three equations. The teammate inducts on `n`, and `omega`
fails on the last line. Read the state after each line: after which line could no tactic close the
goal any more?
-/
namespace ThreeAttempt

theorem three_cases (n : Nat) : ∃ k, n = 3 * k ∨ n = 3 * k + 1 ∨ n = 3 * k + 2 := by
  induction n with
  | zero =>
    exists 0
  | succ m ih =>
    obtain ⟨k, hk⟩ := ih
    exists k
    omega

end ThreeAttempt
