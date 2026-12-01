-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ClearDependent
`revert` and `clear` when another hypothesis mentions the variable. Here `h` says something about
`acc`. What does `revert acc` take back into the goal, and why does `clear acc` refuse?
-/
namespace ClearDependent

/-- Reverse with an accumulator: move each element onto the front of `acc`. -/
def revAcc {α : Type} : List α → List α → List α
  | [], acc => acc
  | x :: rest, acc => revAcc rest (x :: acc)

/-- error: Tactic `clear` failed: variable 'h' depends on 'acc'

xs acc : List Nat
h : acc = []
⊢ revAcc xs acc = revAcc xs []
-/
#guard_msgs in
theorem clear_too_early (xs acc : List Nat) (h : acc = []) : revAcc xs acc = revAcc xs [] := by
  clear acc
  sorry

theorem revert_takes_both (xs acc : List Nat) (h : acc = []) : revAcc xs acc = revAcc xs [] := by
  revert acc -- @at r1 -- @safe
  intro acc h -- @at r2 -- @safe
  rw [h] -- @at r3 -- @safe

end ClearDependent
