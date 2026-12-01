-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SorryInHelper
A teammate proved that insertion sort keeps the length of its input, using a helper lemma about
`orderedInsert`. Lean prints one warning. On which line? Is `insertionSort_length` proved? Read the
output of the last command before you answer.
-/
namespace SorryInHelper

/-- Insert `x` before the first element that is at least `x`. -/
def orderedInsert (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: orderedInsert x ys

/-- Insertion sort. -/
def insertionSort : List Nat → List Nat
  | [] => []
  | x :: xs => orderedInsert x (insertionSort xs)

theorem orderedInsert_length (x : Nat) (ys : List Nat) :
    (orderedInsert x ys).length = ys.length + 1 := by
  sorry

theorem insertionSort_length (xs : List Nat) : (insertionSort xs).length = xs.length := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp only [insertionSort, orderedInsert_length, ih, List.length_cons]

/-- info: 'SorryInHelper.insertionSort_length' depends on axioms: [propext, sorryAx] -/
#guard_msgs in
#print axioms insertionSort_length

end SorryInHelper
