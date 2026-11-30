-- SPDX-License-Identifier: MIT
-- Golden case: `induction` and `cases` alternatives, one on an indexed family.
def double : Nat → Nat
  | 0 => 0
  | n + 1 => double n + 2

theorem double_eq (n : Nat) : double n = 2 * n := by
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [double, ih]
    omega

inductive Ev : Nat → Prop where
  | zero : Ev 0
  | step (n : Nat) : Ev n → Ev (n + 2)

theorem ev_cases (n : Nat) (h : Ev n) : n = 0 ∨ 2 ≤ n := by
  cases h with
  | zero => exact Or.inl rfl
  | step k hk => exact Or.inr (by omega)
