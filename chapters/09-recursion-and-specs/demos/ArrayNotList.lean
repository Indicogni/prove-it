-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ArrayNotList
`IO.FS.Stream.lines` hands the program an `Array String`, and the sort is about `List Nat`. This
attempt keeps the numbers with `filterMap` and sorts them, all in one line. Which type does
`lines.filterMap String.toNat?` have, and is it the one `insertionSort` takes?
-/
namespace ArrayNotList

/-- Put `x` into a sorted list, before the first element that is at least `x`. -/
def insert (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: insert x ys

/-- Insertion sort: insert each element into the sorted rest. -/
def insertionSort : List Nat → List Nat
  | [] => []
  | x :: xs => insert x (insertionSort xs)

/-- Parse the lines and sort the numbers, in one step. -/
def sortNumbers (lines : Array String) : List Nat :=
  insertionSort (lines.filterMap String.toNat?)

end ArrayNotList
