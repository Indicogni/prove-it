-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# InsertPermPreview
The other half of the sort's specification: `insertionSort xs` is a permutation of `xs`, read
"is a permutation of" and written `~`. A preview of lesson 10-05; read it, do not write it yet.
Which rule of `List.Perm` moves `x` past `y`?
-/
namespace InsertPermPreview

open List

/-- Put `x` into a sorted list, before the first element that is at least `x`. -/
def insert (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: insert x ys

/-- Insertion sort: insert each element into the sorted rest. -/
def insertionSort : List Nat → List Nat
  | [] => []
  | x :: xs => insert x (insertionSort xs)

theorem insert_perm (x : Nat) (xs : List Nat) : insert x xs ~ x :: xs := by
  induction xs with
  | nil => exact Perm.refl _
  | cons y ys ih =>
    unfold insert
    split
    · exact Perm.refl _
    · exact (Perm.cons y ih).trans (Perm.swap x y ys)

theorem insertionSort_perm (xs : List Nat) : insertionSort xs ~ xs := by
  induction xs with
  | nil => exact Perm.nil
  | cons x xs ih => exact (insert_perm x (insertionSort xs)).trans (Perm.cons x ih)

/-- info: 'InsertPermPreview.insertionSort_perm' does not depend on any axioms -/
#guard_msgs in
#print axioms insertionSort_perm

end InsertPermPreview
