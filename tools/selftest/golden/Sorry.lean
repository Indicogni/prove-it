-- SPDX-License-Identifier: MIT
-- Golden case: `sorry` as a tactic in one bullet, and as a term.
theorem with_sorry (n : Nat) : n * 0 = 0 := by
  cases n
  · rfl
  · sorry

theorem term_sorry (p : Prop) : p := sorry
