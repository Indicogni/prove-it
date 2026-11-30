-- SPDX-License-Identifier: MIT
-- Golden case: failing steps (`failed`, `after` empty), a failing `rw` rule and its `rw`,
-- unsolved goals at `by`, an unknown identifier, a failure in a nested `by` and in `have … := by`.
theorem with_error (n : Nat) : n + 1 = 1 + n := by
  rfl

theorem rw_fails (a b : Nat) (h : a = b) : b + 0 = a := by
  rw [Nat.mul_comm]
  simp

theorem unsolved (p q : Prop) (hp : p) : p ∧ q := by
  constructor
  exact hp

theorem unknown (p : Prop) : p := by
  exact foo

theorem nested_fail (p : Prop) (hp : p) : p ∧ 1 = 2 := by
  exact ⟨hp, by decide⟩

theorem have_fails (n : Nat) : n + 0 = n := by
  have h : n = n + 1 := by omega
  omega
