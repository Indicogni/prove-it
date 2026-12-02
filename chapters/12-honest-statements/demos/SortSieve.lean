-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SortSieve
The chapter's sorting family. `Sorted` and `SortsTo` are two statements about a list; the five
functions below all claim to sort. Predict each `#eval` before you run it: which
outputs would pass "the result is sorted"? Which would pass "same length"? Which would pass
`SortsTo`, which also counts how often each value occurs?
-/
namespace SortSieve

/-- `ys` is sorted: every element is at most every element after it. -/
def Sorted (ys : List Nat) : Prop := ys.Pairwise (· ≤ ·)

/-- `ys` is `xs` sorted: `ys` is ascending, has the same length as `xs`, and holds each value of
`xs` exactly as often as `xs` does. -/
def SortsTo (xs ys : List Nat) : Prop :=
  Sorted ys ∧ ys.length = xs.length ∧ ∀ x ∈ xs, ys.count x = xs.count x

/-- Insert `x` before the first element that is at least `x`. -/
def orderedInsert (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: orderedInsert x ys

/-- Insertion sort: the honest reference. -/
def insertionSort : List Nat → List Nat
  | [] => []
  | x :: xs => orderedInsert x (insertionSort xs)

/-- Always the empty list. -/
def mySort (_xs : List Nat) : List Nat := []

/-- As many zeros as `xs` has elements. -/
def zeroSort (xs : List Nat) : List Nat := List.replicate xs.length 0

/-- Like `orderedInsert`, but a value that is already there is not inserted again. -/
def insertNoDup (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x < y then x :: y :: ys else if x = y then y :: ys else y :: insertNoDup x ys

/-- Sorts, and drops repeated values. -/
def dedupSort : List Nat → List Nat
  | [] => []
  | x :: xs => insertNoDup x (dedupSort xs)

/-- `dedupSort`, then padded with its last value until the length matches. -/
def padSort (xs : List Nat) : List Nat :=
  dedupSort xs ++ List.replicate (xs.length - (dedupSort xs).length) ((dedupSort xs).getLastD 0)

#eval insertionSort [3, 1, 2, 1] -- @at insertionOut

#eval mySort [3, 1, 2, 1] -- @at myOut

#eval zeroSort [3, 1, 2, 1] -- @at zeroOut

#eval dedupSort [3, 1, 2, 1] -- @at dedupOut

#eval padSort [3, 1, 2, 1] -- @at padOut

theorem insertionSort_sortsTo_sample : SortsTo [3, 1, 2, 1] (insertionSort [3, 1, 2, 1]) := by
  unfold SortsTo Sorted
  decide

theorem mySort_sorted (xs : List Nat) : Sorted (mySort xs) := by
  unfold Sorted mySort
  constructor

theorem mySort_wrong_length : ¬ ∀ xs : List Nat, (mySort xs).length = xs.length := by
  intro h
  have h1 := h [1]
  contradiction

theorem padSort_sample_sorted_length :
    Sorted (padSort [1, 1, 2]) ∧ (padSort [1, 1, 2]).length = [1, 1, 2].length := by
  unfold Sorted
  decide

theorem padSort_not_sortsTo : ¬ SortsTo [1, 1, 2] (padSort [1, 1, 2]) := by
  unfold SortsTo Sorted
  decide

end SortSieve
