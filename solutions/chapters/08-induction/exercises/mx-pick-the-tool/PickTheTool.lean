-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PickTheTool
Three facts about natural numbers and the function `double`. Each one needs a different amount
of work: decide for each which tool fits before you write a line. The file leaves out any number
type other than `Nat`.
-/
namespace PickTheTool

/-- Twice `n`, by adding 2 once per step down to 0. -/
def double : Nat → Nat
  | 0 => 0
  | n + 1 => double n + 2

theorem zero_or_succ (n : Nat) : n = 0 ∨ ∃ m, n = m + 1 := by
  -- >>> GAP g1 (mixed): every natural number is zero or one more than another.
  cases n with
  | zero =>
    left
    rfl
  | succ k =>
    right
    exact ⟨k, by rfl⟩
  -- <<< GAP g1

theorem double_ne_one (n : Nat) : double n ≠ 1 := by
  -- >>> GAP g2 (mixed): double never lands on 1.
  cases n with
  | zero =>
    decide
  | succ k =>
    rw [double]
    omega
  -- <<< GAP g2

theorem le_double (n : Nat) : n ≤ double n := by
  -- >>> GAP g3 (mixed): n is at most double n.
  induction n with
  | zero =>
    decide
  | succ k ih =>
    rw [double]
    omega
  -- <<< GAP g3

end PickTheTool
