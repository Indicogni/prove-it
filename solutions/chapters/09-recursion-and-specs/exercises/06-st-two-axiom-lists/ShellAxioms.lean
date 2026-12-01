-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ShellAxioms
Read-the-state item 09-06-st. The program `sortlines` once more, with one theorem left to prove:
`insertionSort_sorted`. Before you prove it, run `./prove axioms` on this file and read the list
of every declaration, theorems and definitions alike. Answer the questions in `ANSWERS.toml`, prove
the theorem, then run `./prove axioms` again.
-/
namespace ShellAxioms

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

/-- Insertion sort returns a sorted list, for every list. -/
-- >>> GAP g1 (read-state): by induction on the list; the step uses `insert_sorted`.
theorem insertionSort_sorted (xs : List Nat) : Sorted (insertionSort xs) := by
  induction xs
  next => exact Sorted.nil
  next x xs ih => exact insert_sorted x (insertionSort xs) ih
-- <<< GAP g1

/-- What `sortlines` prints is sorted, whatever the lines are. -/
theorem sortNumbers_sorted (lines : Array String) : Sorted (sortNumbers lines) := by
  unfold sortNumbers
  exact insertionSort_sorted (parseNumbers lines)

end ShellAxioms

/-- Print each number of the list on its own line, first to last. -/
def printAll : List Nat → IO Unit
  | [] => return ()
  | n :: ns => do
    IO.println n
    printAll ns

/-- The shell: read standard input, print the sorted numbers, one per line. -/
def main : IO Unit := do
  let stdin ← IO.getStdin
  let lines ← stdin.lines
  printAll (ShellAxioms.sortNumbers lines)
