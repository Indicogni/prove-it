-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SortedOutput
Core 09-06-ex2 (code). The program `sortlines` of lesson 09-06, with its theorem
`sortNumbers_sorted` proved as the model. Two changed programs reuse its parts: `addReading` puts
one more number into the sorted output, and `addChecked` checks that number first, with `Except`
and `do` as in lesson 02-06. What does each promise, for every input? The shell `main` at the end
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

/-- A changed program: one more reading `x`, put into the sorted output. -/
def addReading (x : Nat) (lines : Array String) : List Nat :=
  insert x (sortNumbers lines)

/-- Check a reading: one above `limit` is refused with a message. -/
def checkReading (limit x : Nat) : Except String Nat :=
  if x ≤ limit then Except.ok x else Except.error "reading above the limit"

/-- A stricter program: check the new reading first. A refused reading stops the run with the
message, and nothing is sorted or printed. -/
def addChecked (limit x : Nat) (lines : Array String) : Except String (List Nat) := do
  let y ← checkReading limit x
  return addReading y lines

#guard parseNumbers #["3", "x", "1"] == [3, 1]
#guard sortNumbers #["30", "4", "x", "17"] == [4, 17, 30]
#guard addReading 10 #["30", "4", "x", "17"] == [4, 10, 17, 30]
#guard (addChecked 50 10 #["30", "4", "x", "17"]).toOption == some [4, 10, 17, 30]
#guard (addChecked 50 90 #["30", "4", "x", "17"]).toOption == none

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

/-- What `addReading` prints is sorted, for every extra reading and every input. -/
-- >>> GAP g1 (core): the last step is an `insert`; which theorem covers its input?
theorem addReading_sorted (x : Nat) (lines : Array String) : Sorted (addReading x lines) := by
  unfold addReading
  exact insert_sorted x (sortNumbers lines) (sortNumbers_sorted lines)
-- <<< GAP g1

/-- When `addChecked` succeeds, was the reading within the limit, and is the output sorted? -/
-- >>> GAP g2 (core): unfold, take the `if` apart, then settle each case as the lesson's model does.
theorem addChecked_ok (limit x : Nat) (lines : Array String) (out : List Nat)
    (h : addChecked limit x lines = Except.ok out) : x ≤ limit ∧ Sorted out := by
  unfold addChecked checkReading at h
  split at h
  · cases h
    constructor
    · assumption
    · exact addReading_sorted x lines
  · cases h
-- <<< GAP g2

/-- Can the hypothesis of `addChecked_ok` hold? The reading 10, under the limit 100, with no other
lines, is put through the theorem. -/
theorem addChecked_ok_witness : 10 ≤ 100 ∧ Sorted [10] :=
  addChecked_ok 100 10 #[] [10] rfl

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
