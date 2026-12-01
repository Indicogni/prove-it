-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SortLinesRuns
The pure part of `sortlines`, copied from `examples/SortLines.lean` without its proofs or its
`main`, so that a built program does not replay these `#eval` lines. What does the program print
for each input of lesson 09-06's LAB? `main` prints the list `sortNumbers` returns, one number
per line.
-/
namespace SortLinesRuns

/-- Put `x` into a sorted list, before the first element that is at least `x`. -/
def insert (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: insert x ys

/-- Insertion sort: insert each element into the sorted rest. -/
def insertionSort : List Nat → List Nat
  | [] => []
  | x :: xs => insert x (insertionSort xs)

/-- The lines that read as numbers, in input order. Every other line is dropped. -/
def parseNumbers (lines : Array String) : List Nat :=
  lines.toList.filterMap String.toNat?

/-- The pure part of the program: parse the lines, then sort the numbers. -/
def sortNumbers (lines : Array String) : List Nat :=
  insertionSort (parseNumbers lines)

#eval parseNumbers #["30", "4", "x", "17"] -- @at parse1
#eval sortNumbers #["30", "4", "x", "17"] -- @at run1
#eval sortNumbers #["4_2", " 42", "-3", "007"] -- @at run2

end SortLinesRuns
