-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Nat.Notation
import Mathlib.Util.CountHeartbeats
/-!
# CountHeartbeatsTri
Lesson 42-01, math lens: Mathlib's `#count_heartbeats in` reports how many heartbeats (in
thousands, the unit of `maxHeartbeats`) one declaration used. Three proofs of one claim about
triangular numbers. Open the file and read the three counts: which proof is cheapest, and how
does the cost of `decide` grow with the bound?
-/
namespace CountHeartbeatsTri

/-- The `n`-th triangular number, `0 + 1 + ⋯ + n`. -/
def tri : ℕ → ℕ
  | 0 => 0
  | n + 1 => tri n + (n + 1)

/-- Gauss's formula, doubled so that no division appears. -/
theorem two_mul_tri (n : ℕ) : 2 * tri n = n * (n + 1) := by
  induction n with
  | zero => rfl
  | succ k ih =>
    simp only [tri, Nat.mul_add, Nat.add_mul, Nat.mul_one, Nat.one_mul] at *
    omega

/-- Every triangular number is at most the square. -/
theorem tri_le (n : ℕ) : tri n ≤ n * n := by
  have h := two_mul_tri n
  have h2 := Nat.le_mul_self n
  simp only [Nat.mul_add, Nat.mul_one] at h
  omega

#count_heartbeats in
theorem by_decide_40 : ∀ n < 40, tri n ≤ n * n := by
  decide

#count_heartbeats in
theorem by_decide_80 : ∀ n < 80, tri n ≤ n * n := by
  decide

#count_heartbeats in
theorem by_lemma_80 : ∀ n < 80, tri n ≤ n * n := by
  intro n _
  exact tri_le n

end CountHeartbeatsTri
