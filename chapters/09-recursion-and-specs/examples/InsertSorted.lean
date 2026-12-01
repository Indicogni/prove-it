-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# InsertSorted
Insertion sort on natural numbers, and a proof that what it returns is sorted. `insert_sorted`
follows the rules that built the proof of `Sorted xs`; `insertionSort_sorted` follows the list.
How many cases does each induction give, and which case needs the induction hypothesis taken
apart? The file says nothing about keeping the elements of the list.
-/
namespace InsertSorted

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

#eval insertionSort [5, 2, 8, 1, 9, 3] -- @at run1
#eval insert 4 [1, 3, 5, 7] -- @at run2

/-- Inserting into a sorted list gives a sorted list. The proof asks which rule built `h`. In the
last rule, `insert` goes past `y`: what does the induction hypothesis say about the rest? -/
theorem insert_sorted (x : Nat) (xs : List Nat) (h : Sorted xs) : Sorted (insert x xs) := by
  induction h -- @at i1
  next =>
    exact Sorted.single x -- @at n1
  next y =>
    unfold insert -- @at s1
    split -- @at s2
    · exact Sorted.cons x y [] (by assumption) (Sorted.single y) -- @at s3
    · rw [insert] -- @at s4
      exact Sorted.cons y x [] (by omega) (Sorted.single x) -- @at s5
  next y z rest hyz hs ih =>
    unfold insert -- @at c1
    split -- @at c2
    · exact Sorted.cons x y (z :: rest) (by assumption) (Sorted.cons y z rest hyz hs) -- @at c3
    · rw [insert] at ih -- @at c4
      rw [insert] -- @at c5
      split -- @at c6
      · split at ih -- @at c7
        · exact Sorted.cons y x (z :: rest) (by omega) ih -- @at c8
        · omega -- @at c9
      · split at ih -- @at c10
        · omega -- @at c11
        · exact Sorted.cons y z (insert x rest) hyz ih -- @at c12

/-- The whole sort returns a sorted list. This induction is on the list, not on a proof: how many
cases does it give? -/
theorem insertionSort_sorted (xs : List Nat) : Sorted (insertionSort xs) := by
  induction xs -- @at t1
  next => exact Sorted.nil -- @at t2
  next x xs ih => exact insert_sorted x (insertionSort xs) ih -- @at t3

end InsertSorted
