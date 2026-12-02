-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Tactic.Ring
/-!
# EvenAttempt
A teammate's attempt, for checkpoint CP3-M. The claim: a number times the next number is always
even. The teammate split the product, then wrote divisibility as a remainder, and stopped at the
`sorry`. They now wonder whether the claim is false. Read the state after each line: is every goal
still true for every `n`?
-/
namespace EvenAttempt

theorem two_dvd_mul_succ (n : ℕ) : 2 ∣ n * (n + 1) := by
  apply Dvd.dvd.mul_right
  rw [Nat.dvd_iff_mod_eq_zero]
  sorry

end EvenAttempt
