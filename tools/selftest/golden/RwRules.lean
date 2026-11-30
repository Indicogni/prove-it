-- SPDX-License-Identifier: MIT
-- Golden case: one step per `rw` rule, a rewrite `at` a hypothesis, the closing `rfl`.
theorem rw_rules (a b c : Nat) (h1 : a = b) (h2 : b = c) : a + 0 = c := by
  rw [Nat.add_zero, h1, h2]

theorem rw_at (a b : Nat) (h : a = b) (hb : b = 3) : a = 3 := by
  rw [hb] at h
  exact h
