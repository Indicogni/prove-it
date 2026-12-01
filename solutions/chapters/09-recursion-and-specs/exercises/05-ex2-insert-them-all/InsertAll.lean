-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# InsertAll
Core 09-05-ex2 (code). `insertionSort` inserts the head into the sorted rest. `insertAll` sorts
the other way round: it carries a sorted list `ys` and inserts the elements of `xs` into it one at
a time, as a loop with an accumulator does. `insert_sorted` and `insertionSort_sorted` are proved
as models. Prove that `insertAll` also returns a sorted list.
-/
namespace InsertAll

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

/-- Insert every element of the first list into the second, front to back. Started with an empty
second list, it is a sort. -/
def insertAll : List Nat → List Nat → List Nat
  | [], ys => ys
  | x :: xs, ys => insertAll xs (insert x ys)

/-- Model: inserting into a sorted list gives a sorted list. -/
theorem insert_sorted (x : Nat) (xs : List Nat) (h : Sorted xs) : Sorted (insert x xs) := by
  induction h
  case nil =>
    exact Sorted.single x
  case single y =>
    unfold insert
    split
    · exact Sorted.cons x y [] (by assumption) (Sorted.single y)
    · rw [insert]
      exact Sorted.cons y x [] (by omega) (Sorted.single x)
  case cons y z rest hyz hs ih =>
    unfold insert
    split
    · exact Sorted.cons x y (z :: rest) (by assumption) (Sorted.cons y z rest hyz hs)
    · rw [insert] at ih
      rw [insert]
      split
      · split at ih
        · exact Sorted.cons y x (z :: rest) (by omega) ih
        · omega
      · split at ih
        · omega
        · exact Sorted.cons y z (insert x rest) hyz ih

/-- Model: the whole sort returns a sorted list, by induction on the list. -/
theorem insertionSort_sorted (xs : List Nat) : Sorted (insertionSort xs) := by
  induction xs
  next => exact Sorted.nil
  next x xs ih => exact insert_sorted x (insertionSort xs) ih

/-- Inserting all of `xs` into a sorted `ys` gives a sorted list. -/
-- >>> GAP g1 (core): prove it for every sorted `ys`, by induction on `xs`.
theorem insertAll_sorted (xs ys : List Nat) (h : Sorted ys) : Sorted (insertAll xs ys) := by
  induction xs generalizing ys
  next => exact h
  next x xs ih => exact ih (insert x ys) (insert_sorted x ys h)
-- <<< GAP g1

/-- The sort that starts from an empty list returns a sorted list. -/
-- >>> GAP g2 (core): use `insertAll_sorted`.
theorem insertAll_nil_sorted (xs : List Nat) : Sorted (insertAll xs []) := by
  exact insertAll_sorted xs [] Sorted.nil
-- <<< GAP g2

/-- Witness: `insertAll_sorted` with a sorted second list that is not empty. -/
theorem insertAll_sorted_witness : Sorted (insertAll [3, 1] [2]) :=
  insertAll_sorted [3, 1] [2] (Sorted.single 2)

end InsertAll
