-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SortLines
The program `sortlines`: read lines from standard input, keep the ones that are numbers, sort
them with insertion sort, and print them one per line. A theorem says the sort returns a sorted
list. Which lines of this file does that theorem say something about, and which does it leave
alone?
-/
namespace SortLines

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

/-- Inserting into a sorted list gives a sorted list (lesson 09-05). -/
theorem insert_sorted (x : Nat) (xs : List Nat) (h : Sorted xs) : Sorted (insert x xs) := by
  induction h
  next =>
    exact Sorted.single x
  next y =>
    unfold insert
    split
    · exact Sorted.cons x y [] (by assumption) (Sorted.single y)
    · rw [insert]
      exact Sorted.cons y x [] (by omega) (Sorted.single x)
  next y z rest hyz hs ih =>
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

/-- Insertion sort returns a sorted list, for every list (lesson 09-05). -/
theorem insertionSort_sorted (xs : List Nat) : Sorted (insertionSort xs) := by
  induction xs
  next => exact Sorted.nil
  next x xs ih => exact insert_sorted x (insertionSort xs) ih

/-- The lines that read as numbers, in input order. Every other line is dropped. -/
def parseNumbers (lines : Array String) : List Nat :=
  lines.toList.filterMap String.toNat?

/-- The pure part of the program: parse the lines, then sort the numbers. -/
def sortNumbers (lines : Array String) : List Nat :=
  insertionSort (parseNumbers lines)

/-- Whatever the lines are, is the list the program prints sorted? -/
theorem sortNumbers_sorted (lines : Array String) : Sorted (sortNumbers lines) := by
  unfold sortNumbers -- @at u1
  exact insertionSort_sorted (parseNumbers lines) -- @at u2

#guard sortNumbers #["30", "4", "x", "17"] == [4, 17, 30]
#guard sortNumbers #["4_2", " 42", "-3", "007"] == [7, 42]

end SortLines

/-- Print each number of the list on its own line, first to last. -/
def printAll : List Nat → IO Unit
  | [] => return ()
  | n :: ns => do
    IO.println n
    printAll ns

/-- The shell: read every line of standard input, then print the sorted numbers, one per line. -/
def main : IO Unit := do
  let stdin ← IO.getStdin
  let lines ← stdin.lines
  printAll (SortLines.sortNumbers lines)
