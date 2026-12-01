-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OmegaBeforeUnfold
Lesson 08-02's error. The step case of `length_append` has the hypothesis `ih` in its context,
and the proof hands the goal to `omega` straight away. What does `omega` see in the goal?
-/
namespace OmegaBeforeUnfold

/-- The number of elements: none in `[]`, one more than the rest in `x :: rest`. -/
def length {α : Type} : List α → Nat
  | [] => 0
  | _ :: rest => length rest + 1

/-- Join two lists: the elements of the first, then the elements of the second. -/
def append {α : Type} : List α → List α → List α
  | [], ys => ys
  | x :: rest, ys => x :: append rest ys

theorem length_append {α : Type} (xs ys : List α) :
    length (append xs ys) = length xs + length ys := by
  induction xs with
  | nil =>
    rw [append, length]
    omega
  | cons x rest ih =>
    omega

end OmegaBeforeUnfold
