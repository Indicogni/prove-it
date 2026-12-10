-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import OddSumLib
/-!
# OddSumClient
The twin of Gate 42: five facts about `oddSum n`, the sum of the first `n` odd numbers, proved
against version 1 of the library `OddSumLib`. `./prove check --gate 42 --twin` runs this file
against version 1 and against version 2; every proof must pass against both. Each GAP region has,
in a comment above it, the proof that passed against version 1. The file says nothing about sums
of other sequences.
-/
namespace OddSumClient

open OddSumLib

/-- The first five odd numbers, 1 + 3 + 5 + 7 + 9, sum to 25. -/
theorem oddSum_five : oddSum 5 = 25 := by
  -- The version-1 proof was:
  --   rfl
  -- >>> GAP g1 (gate): a proof that passes against version 1 and version 2.
  rw [oddSum_eq]
  -- <<< GAP g1

/-- Consecutive sums differ by the next odd number. -/
theorem oddSum_step (n : Nat) : oddSum (n + 1) - oddSum n = 2 * n + 1 := by
  -- The version-1 proof was:
  --   simp
  -- >>> GAP g2 (gate): a proof that passes against version 1 and version 2.
  rw [oddSum_succ]
  omega
  -- <<< GAP g2

/-- A sum of at least one odd number is positive. -/
theorem oddSum_pos (n : Nat) (h : 0 < n) : 0 < oddSum n := by
  -- The version-1 proof was:
  --   cases n with
  --   | zero => omega
  --   | succ k =>
  --     have hk := oddSum_succ k
  --     omega
  -- >>> GAP g3 (gate): a proof that passes against version 1 and version 2.
  cases n with
  | zero => omega
  | succ k =>
    rw [oddSum_succ]
    omega
  -- <<< GAP g3

/-- Two more odd numbers, `2n + 1` and `2n + 3`, add `4n + 4`. -/
theorem oddSum_add_two (n : Nat) : oddSum (n + 2) = oddSum n + 4 * n + 4 := by
  -- The version-1 proof was:
  --   show oddSum n + (2 * n + 1) + (2 * (n + 1) + 1) = oddSum n + 4 * n + 4
  --   omega
  -- >>> GAP g4 (gate): a proof that passes against version 1 and version 2.
  show oddSum n + (2 * n + 1) + (2 * (n + 1) + 1) = oddSum n + 4 * n + 4
  omega
  -- <<< GAP g4

/-- A divisor of `n` divides the sum of the first `n` odd numbers. -/
theorem dvd_oddSum (k n : Nat) (h : k ∣ n) : k ∣ oddSum n := by
  -- The version-1 proof was:
  --   rw [oddSum_eq]
  --   exact Nat.dvd_mul_right_of_dvd h n
  -- >>> GAP g5 (gate): a proof that passes against version 1 and version 2.
  rw [oddSum_eq]
  exact Nat.dvd_mul_right_of_dvd h n
  -- <<< GAP g5

end OddSumClient
