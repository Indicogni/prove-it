-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# InsertLength
Mixed item for chapter 12. The insertion sort of this chapter's sorting family. Inserting one
value makes a list one longer, and so sorting keeps the length. Both statements are about every
list, so a test on a few lists does not settle them. The file says nothing about whether the
output is sorted or holds the right values; that is the rest of `SortsTo`.
-/
namespace InsertLength

/-- Insert `x` before the first element that is at least `x`. -/
def orderedInsert (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: orderedInsert x ys

/-- Insertion sort: insert each element into the sorted rest. -/
def insertionSort : List Nat → List Nat
  | [] => []
  | x :: xs => orderedInsert x (insertionSort xs)

-- >>> GAP g1 (mixed): inserting a value makes the list one longer.
theorem orderedInsert_length (x : Nat) (ys : List Nat) :
    (orderedInsert x ys).length = ys.length + 1 := by
  induction ys with
  | nil => rfl
  | cons y ys ih =>
    by_cases h : x ≤ y
    · simp [orderedInsert, h]
    · simp [orderedInsert, h, ih]
-- <<< GAP g1

-- >>> GAP g2 (mixed): sorting keeps the length.
theorem insertionSort_length (xs : List Nat) : (insertionSort xs).length = xs.length := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp [insertionSort, orderedInsert_length, ih]
-- <<< GAP g2

end InsertLength
