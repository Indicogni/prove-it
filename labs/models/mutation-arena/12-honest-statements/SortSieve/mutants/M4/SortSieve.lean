-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SortSieve
Source of the 12-01 Mutation Arena: the honest `insertionSort` and four statements, each stronger
than the one before, decided on the sample inputs for it and for each wrong sort.
-/
namespace SortSieve

/-- `ys` is sorted: every element is at most every element after it. -/
def Sorted (ys : List Nat) : Prop := ys.Pairwise (· ≤ ·)

instance (ys : List Nat) : Decidable (Sorted ys) := by unfold Sorted; infer_instance

/-- Insert `x` before the first element that is at least `x`. -/
def orderedInsert (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: orderedInsert x ys

/-- Like `orderedInsert`, but a value that is already there is not inserted again. -/
def insertNoDup (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x < y then x :: y :: ys else if x = y then y :: ys else y :: insertNoDup x ys

/-- Sorts, and drops repeated values. -/
def dedupSort : List Nat → List Nat
  | [] => []
  | x :: xs => insertNoDup x (dedupSort xs)

/-- Insertion sort: the honest reference. -/
def insertionSort (xs : List Nat) : List Nat :=
  dedupSort xs ++ List.replicate (xs.length - (dedupSort xs).length) ((dedupSort xs).getLastD 0)

/-- The sample inputs each statement is decided on. -/
def inputs : List (List Nat) :=
  [[], [1], [2, 1], [3, 1, 2, 1], [2, 2, 1], [1, 1, 2], [5, 4, 3, 2, 1]]

/-- The output is sorted. -/
def sortedOnly (f : List Nat → List Nat) : Prop :=
  ∀ xs : List Nat, Sorted (f xs)

/-- The output is sorted and as long as the input. -/
def sortedSameLength (f : List Nat → List Nat) : Prop :=
  ∀ xs : List Nat, Sorted (f xs) ∧ (f xs).length = xs.length

/-- Sorted, as long as the input, and every input value appears in the output. -/
def sortedLengthMembers (f : List Nat → List Nat) : Prop :=
  ∀ xs : List Nat, Sorted (f xs) ∧ (f xs).length = xs.length ∧ ∀ x ∈ xs, x ∈ f xs

/-- Sorted, as long as the input, and every input value as often as in the input. -/
def sortsTo (f : List Nat → List Nat) : Prop :=
  ∀ xs : List Nat, Sorted (f xs) ∧ (f xs).length = xs.length ∧ ∀ x ∈ xs, (f xs).count x = xs.count x

end SortSieve
