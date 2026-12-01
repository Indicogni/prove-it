-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# InsertPerm
Stretch for lesson 10-05: the permutation half of insertion sort's specification, which lesson
09-05 showed in a preview. Lesson 09-05 proves that `insertionSort` returns a sorted list. Here
you prove that it keeps every element: its output is a permutation of its input. `~` is read
"is a permutation of" and needs `open List` (lesson 09-02). The two halves together are the
specification of 09-02; neither says anything about speed.
-/
namespace InsertPerm

open List

/-- Insert `x` before the first element that is at least `x`. -/
def insert (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: insert x ys

/-- Insertion sort: insert each element into the sorted rest. -/
def insertionSort : List Nat → List Nat
  | [] => []
  | x :: xs => insert x (insertionSort xs)

/-- Inserting `x` gives a rearrangement of `x` put in front. -/
-- >>> GAP g1 (stretch): induction on xs; in the step, split on x ≤ y and chain permutations.
theorem insert_perm (x : Nat) (xs : List Nat) : insert x xs ~ x :: xs := by
  induction xs with
  | nil => simp [insert]
  | cons y ys ih =>
    by_cases h : x ≤ y
    · simp [insert, h]
    · simp [insert, h]
      exact (ih.cons y).trans (Perm.swap x y ys)
-- <<< GAP g1

/-- Insertion sort keeps every element: its output is a permutation of its input. -/
-- >>> GAP g2 (stretch): induction on xs; chain insert_perm with the induction hypothesis.
theorem sort_perm (xs : List Nat) : insertionSort xs ~ xs := by
  induction xs with
  | nil => simp [insertionSort]
  | cons x xs ih =>
    simp only [insertionSort]
    exact (insert_perm x _).trans (ih.cons x)
-- <<< GAP g2

end InsertPerm
