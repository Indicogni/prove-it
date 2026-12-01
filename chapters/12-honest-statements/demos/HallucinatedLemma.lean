-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HallucinatedLemma
A pull request's description says: "Sortedness of `insertionSort` follows from the library lemma
`List.sorted_insertionSort`; the file builds." Check the file. Where does Lean stop, and what does
the message say about the lemma?
-/
namespace HallucinatedLemma

/-- `ys` is sorted: every element is at most every element after it. -/
def Sorted (ys : List Nat) : Prop := ys.Pairwise (· ≤ ·)

/-- Insert `x` before the first element that is at least `x`. -/
def orderedInsert (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: orderedInsert x ys

/-- Insertion sort. -/
def insertionSort : List Nat → List Nat
  | [] => []
  | x :: xs => orderedInsert x (insertionSort xs)

theorem insertionSort_sorted (xs : List Nat) : Sorted (insertionSort xs) :=
  List.sorted_insertionSort xs

end HallucinatedLemma
