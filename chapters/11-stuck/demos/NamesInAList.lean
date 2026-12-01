-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NamesInAList
Read-the-state item 11-06-st: an induction on a list, written without `with`. `trace_state`
prints the state twice: before any renaming, and after one `rename_i`. Which names in the
first state can a later line type, and which hypothesis did `rename_i ih` name?
-/
namespace NamesInAList

/-- The sum of a list of numbers. -/
def sumList : List Nat → Nat
  | [] => 0
  | x :: xs => x + sumList xs

/--
trace: case cons
ys : List Nat
head✝ : Nat
tail✝ : List Nat
tail_ih✝ : sumList (tail✝ ++ ys) = sumList tail✝ + sumList ys
⊢ sumList (head✝ :: tail✝ ++ ys) = sumList (head✝ :: tail✝) + sumList ys
---
trace: case cons
ys : List Nat
head✝ : Nat
tail✝ : List Nat
ih : sumList (tail✝ ++ ys) = sumList tail✝ + sumList ys
⊢ sumList (head✝ :: tail✝ ++ ys) = sumList (head✝ :: tail✝) + sumList ys
-/
#guard_msgs in
theorem sumList_append (xs ys : List Nat) : sumList (xs ++ ys) = sumList xs + sumList ys := by
  induction xs
  · show sumList ys = 0 + sumList ys
    omega
  · trace_state -- @at n1
    rename_i ih -- @at n2
    trace_state
    simp only [List.cons_append, sumList, ih]
    omega

end NamesInAList
