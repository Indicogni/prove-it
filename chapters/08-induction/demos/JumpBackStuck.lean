-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# JumpBackStuck
Lesson 08-05's error. `pairs xs` counts how many pairs it can take from the front of a list, two
elements at a time. Plain induction on `xs` gives a hypothesis about the list one element
shorter. The proof hands the step to `omega`. Which `pairs` does the hypothesis mention, and
which one does the goal mention?
-/
namespace JumpBackStuck

/-- The number of elements: none in `[]`, one more than the rest in `x :: rest`. -/
def length {α : Type} : List α → Nat
  | [] => 0
  | _ :: rest => length rest + 1

/-- Pairs taken from the front, two elements at a time; a last odd element is left over. -/
def pairs {α : Type} : List α → Nat
  | [] => 0
  | [_] => 0
  | _ :: _ :: rest => pairs rest + 1

theorem pairs_le {α : Type} (xs : List α) : 2 * pairs xs ≤ length xs := by
  induction xs with
  | nil =>
    rw [pairs, length]
    omega
  | cons x rest ih =>
    rw [length] -- @at stuck
    omega

end JumpBackStuck
