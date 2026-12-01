-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BadSort
What should a sorting function promise? Four functions on lists of numbers, three of them wrong,
checked against candidate specifications on the input `[3, 1, 2]`. Which specification rejects
every wrong one, and which wrong one does each weaker specification let through?
-/
namespace BadSort

open List

/-- `Sorted xs`: the list is in non-decreasing order. Three rules build every proof of it. -/
inductive Sorted : List Nat → Prop
  | nil : Sorted []
  | single (x : Nat) : Sorted [x]
  | cons (x y : Nat) (rest : List Nat) : x ≤ y → Sorted (y :: rest) → Sorted (x :: y :: rest)

/-- Put `x` into a sorted list, before the first element that is at least `x`. -/
def insert (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: insert x ys

/-- Insertion sort: insert each element into the sorted rest. -/
def insertionSort : List Nat → List Nat
  | [] => []
  | x :: xs => insert x (insertionSort xs)

/-- A "sort" that throws its input away. -/
def badSort (_ : List Nat) : List Nat := []

/-- A "sort" that keeps the length and forgets the elements. -/
def zeroSort : List Nat → List Nat
  | [] => []
  | _ :: xs => 0 :: zeroSort xs

/-- A "sort" that returns its input unchanged. -/
def idSort (xs : List Nat) : List Nat := xs

#eval badSort [3, 1, 2] -- @at outBad
#eval zeroSort [3, 1, 2] -- @at outZero
#eval idSort [3, 1, 2] -- @at outId
#eval insertionSort [3, 1, 2] -- @at outIns

#guard insertionSort [3, 1, 2] == [1, 2, 3]

/-- Every output of `badSort` is sorted, for every input. Is `badSort` a sort? -/
theorem badSort_sorted : ∀ xs, Sorted (badSort xs) := fun _ => Sorted.nil

/-! ## Spec 1: `Sorted ys` -/

theorem zeroSort_sorted : Sorted (zeroSort [3, 1, 2]) := by
  show Sorted [0, 0, 0]
  apply Sorted.cons
  · omega
  · apply Sorted.cons
    · omega
    · exact Sorted.single 0

theorem idSort_not_sorted : ¬ Sorted (idSort [3, 1, 2]) := by
  show ¬ Sorted [3, 1, 2]
  intro h
  cases h
  next h31 _ => omega

theorem insertionSort_sorted : Sorted (insertionSort [3, 1, 2]) := by
  show Sorted [1, 2, 3]
  apply Sorted.cons
  · omega
  · apply Sorted.cons
    · omega
    · exact Sorted.single 3

/-! ## Spec 2: `Sorted ys` and the same length -/

theorem badSort_length : (badSort [3, 1, 2]).length ≠ [3, 1, 2].length := by decide

theorem zeroSort_length : (zeroSort [3, 1, 2]).length = [3, 1, 2].length := by decide

theorem idSort_length : (idSort [3, 1, 2]).length = [3, 1, 2].length := by decide

theorem insertionSort_length : (insertionSort [3, 1, 2]).length = [3, 1, 2].length := by decide

/-! ## Spec 3: `ys ~ xs`, read "`ys` is a permutation of `xs`" -/

theorem badSort_not_perm : ¬ (badSort [3, 1, 2] ~ [3, 1, 2]) := by decide

theorem zeroSort_not_perm : ¬ (zeroSort [3, 1, 2] ~ [3, 1, 2]) := by decide

theorem idSort_perm : idSort [3, 1, 2] ~ [3, 1, 2] := by decide

theorem insertionSort_perm : insertionSort [3, 1, 2] ~ [3, 1, 2] := by decide

/-! ## Spec 4: both halves -/

/-- `ys` is a sort of `xs`: it is sorted, and it is a permutation of `xs`. -/
def IsSortOf (ys xs : List Nat) : Prop := Sorted ys ∧ ys ~ xs

theorem insertionSort_isSortOf : IsSortOf (insertionSort [3, 1, 2]) [3, 1, 2] :=
  ⟨insertionSort_sorted, insertionSort_perm⟩

end BadSort
