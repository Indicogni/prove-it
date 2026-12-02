-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.List.Sort
/-!
# MathlibSort
Lesson 09-02 states "`ys` sorts `xs`" as two halves: `ys` is in order, and `ys ~ xs`. Core Lean
proves both for its merge sort. Mathlib does the same for its own insertion sort, and states
sortedness once for every order, not only for `Nat`. This file is the lesson's live link: open it
in the Lean playground and read each card, then the two halves on `[3, 1, 2]` and on every list.
Every output is pinned with `#guard_msgs` on the course's Lean and Mathlib pin.
-/
namespace MathlibSort

open List

/-! ## The cards -/

-- Mathlib's sortedness: `l.SortedLE` says `l` is in non-decreasing order, for any order.
/-- info: List.SortedLE.{u_1} {α : Type u_1} [Preorder α] (l : List α) : Prop -/
#guard_msgs in
#check List.SortedLE

/-- info: List.insertionSort.{u_1} {α : Type u_1} (r : α → α → Prop) [DecidableRel r] : List α → List α -/
#guard_msgs in
#check List.insertionSort

-- The order half.
/--
info: List.sortedLE_insertionSort.{u_1} {α : Type u_1} {l : List α} [LinearOrder α] :
  (insertionSort (fun x1 x2 => x1 ≤ x2) l).SortedLE
-/
#guard_msgs in
#check List.sortedLE_insertionSort

-- The permutation half.
/--
info: List.perm_insertionSort.{u_1} {α : Type u_1} (r : α → α → Prop) [DecidableRel r] (l : List α) : insertionSort r l ~ l
-/
#guard_msgs in
#check List.perm_insertionSort

-- Mathlib's `SortedLE` and core's `List.Pairwise (· ≤ ·)` say the same thing.
/--
info: List.sortedLE_iff_pairwise.{u_1} {α : Type u_1} {l : List α} [Preorder α] :
  l.SortedLE ↔ List.Pairwise (fun x1 x2 => x1 ≤ x2) l
-/
#guard_msgs in
#check List.sortedLE_iff_pairwise

/-! ## Both halves on one list -/

/-- info: [1, 2, 3] -/
#guard_msgs in
#eval [3, 1, 2].insertionSort (· ≤ ·)

example : ([3, 1, 2].insertionSort (· ≤ ·)).SortedLE := sortedLE_insertionSort

example : [3, 1, 2].insertionSort (· ≤ ·) ~ [3, 1, 2] := perm_insertionSort _ _

/-! ## Both halves on every list, in any linear order

The lesson's `IsSortOf ys xs` is `Sorted ys ∧ ys ~ xs` on `List Nat`. Here is the same pair of
promises for every list whose elements carry a linear order: `Nat`, `Int`, `ℚ`, `ℝ`. -/

theorem insertionSort_sorts {α : Type} [LinearOrder α] (xs : List α) :
    (xs.insertionSort (· ≤ ·)).SortedLE ∧ xs.insertionSort (· ≤ ·) ~ xs :=
  ⟨sortedLE_insertionSort, perm_insertionSort _ xs⟩

end MathlibSort
