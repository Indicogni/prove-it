-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TwoValues
Lesson 40-03, the Tactic Predictor. The chapter's first goal once more: `xs` is a batch of `n`
sensor readings, `h` says `n` is 2, and the goal says the batch lists 2 readings. Which first move
keeps the goal provable, and what does each of the other moves do? The file says nothing about
how the readings were taken.
-/
namespace TwoValues

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Forget the length: the values, in order, as a list. -/
def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | nil => []
  | cons a xs => a :: xs.toList

/-- The list a vector forgets to has exactly the length the type promised. -/
theorem toList_length {α : Type} {n : Nat} (xs : Vec α n) : xs.toList.length = n := by
  induction xs with
  | nil => rfl
  | cons a xs ih => simp [Vec.toList, ih]

/-- A batch of `n` readings, and `n` is 2. The goal never shows `n`. Which first move keeps it
provable? -/
theorem two_values {n : Nat} (xs : Vec Nat n) (h : n = 2) : xs.toList.length = 2 := by
  cases h -- @at t1
  exact toList_length xs -- @at t2

/-- The same goal, with `h` left alone at first. Which lemma takes the hidden `n` out of the goal,
and what is left to prove after it? -/
theorem two_values' {n : Nat} (xs : Vec Nat n) (h : n = 2) : xs.toList.length = 2 := by
  rw [toList_length] -- @at l1
  exact h -- @at l2

end TwoValues
