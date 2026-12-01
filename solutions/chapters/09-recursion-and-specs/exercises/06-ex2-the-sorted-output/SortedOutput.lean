-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SortedOutput
Core 09-06-ex2 (code). The program `sortlines` of lesson 09-06, with its theorem
`sortNumbers_sorted` proved as the model. Two changed programs reuse its parts: `sortUpTo` keeps
only the numbers up to a limit before sorting, and `addReading` puts one more number into the
sorted output. Prove that each prints a sorted list, for every input. The shell `main` at the end
is supplied and unproved.
-/
namespace SortedOutput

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

/-- The lines that read as numbers, in input order. Every other line is dropped. -/
def parseNumbers (lines : Array String) : List Nat :=
  lines.toList.filterMap String.toNat?

/-- The pure part of `sortlines`: parse the lines, then sort the numbers. -/
def sortNumbers (lines : Array String) : List Nat :=
  insertionSort (parseNumbers lines)

/-- The numbers up to `limit`, in input order. -/
def parseUpTo (limit : Nat) (lines : Array String) : List Nat :=
  (parseNumbers lines).filter (fun n => n ≤ limit)

/-- A changed program: sort only the numbers up to `limit`. -/
def sortUpTo (limit : Nat) (lines : Array String) : List Nat :=
  insertionSort (parseUpTo limit lines)

/-- Another changed program: one more reading `x`, put into the sorted output. -/
def addReading (x : Nat) (lines : Array String) : List Nat :=
  insert x (sortNumbers lines)

#guard parseNumbers #["3", "x", "1"] == [3, 1]
#guard sortNumbers #["30", "4", "x", "17"] == [4, 17, 30]
#guard sortUpTo 20 #["30", "4", "x", "17"] == [4, 17]
#guard addReading 10 #["30", "4", "x", "17"] == [4, 10, 17, 30]

/-- Inserting into a sorted list gives a sorted list (lesson 09-05). -/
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

/-- Insertion sort returns a sorted list, for every list (lesson 09-05). -/
theorem insertionSort_sorted (xs : List Nat) : Sorted (insertionSort xs) := by
  induction xs
  next => exact Sorted.nil
  next x xs ih => exact insert_sorted x (insertionSort xs) ih

/-- The model: what `sortlines` prints is sorted, whatever the lines are. -/
theorem sortNumbers_sorted (lines : Array String) : Sorted (sortNumbers lines) := by
  unfold sortNumbers
  exact insertionSort_sorted (parseNumbers lines)

/-- What `sortUpTo` prints is sorted, for every limit and every input. -/
-- >>> GAP g1 (core): follow the model; only the list handed to the sort has changed.
theorem sortUpTo_sorted (limit : Nat) (lines : Array String) : Sorted (sortUpTo limit lines) := by
  unfold sortUpTo
  exact insertionSort_sorted (parseUpTo limit lines)
-- <<< GAP g1

/-- What `addReading` prints is sorted, for every extra reading and every input. -/
-- >>> GAP g2 (core): the last step is an `insert`; which theorem covers its input?
theorem addReading_sorted (x : Nat) (lines : Array String) : Sorted (addReading x lines) := by
  unfold addReading
  exact insert_sorted x (sortNumbers lines) (sortNumbers_sorted lines)
-- <<< GAP g2

end SortedOutput

/-- Print each number of the list on its own line, first to last. -/
def printAll : List Nat → IO Unit
  | [] => return ()
  | n :: ns => do
    IO.println n
    printAll ns

/-- The shell of `sortlines`, supplied: read standard input, print the sorted numbers. -/
def main : IO Unit := do
  let stdin ← IO.getStdin
  let lines ← stdin.lines
  printAll (SortedOutput.sortNumbers lines)
