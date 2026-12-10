-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RewriteBackwards
Lesson 40-03. The hook's goal once more: `rw [h]` was refused because `n` hides in the type of
`xs`. Rewrite in the other direction, turning `2` into `n`. Does the motive typecheck this time?
What does the goal look like after the step?
-/
namespace RewriteBackwards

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

theorem two_values {n : Nat} (xs : Vec Nat n) (h : n = 2) : xs.toList.length = 2 := by
  rw [← h] -- @at b1
  exact toList_length xs -- @at b2

end RewriteBackwards
