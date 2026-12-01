-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SortedTail
Core item for lesson 08-06, code lens: what a proof of `Sorted (x :: y :: rest)` tells you. Three
worked proofs are supplied as models; the last two theorems are yours. The file says nothing
about any sorting function.
-/
namespace SortedTail

/-- A list of numbers in non-decreasing order (each element at most the next), as rules: the
empty list is sorted; a list of one element is sorted; and `x :: y :: rest` is sorted when
`x ≤ y` and `y :: rest` is sorted. -/
inductive Sorted : List Nat → Prop where
  | nil : Sorted []
  | single (x : Nat) : Sorted [x]
  | cons (x y : Nat) (rest : List Nat) (hxy : x ≤ y) (h : Sorted (y :: rest)) :
      Sorted (x :: y :: rest)

/-- Model: build a proof by applying rules. -/
theorem sorted_125 : Sorted [1, 2, 5] := by
  apply Sorted.cons
  · omega
  · apply Sorted.cons
    · omega
    · exact Sorted.single 5

/-- Model: refute by asking which rule could have built the proof. -/
theorem not_sorted_21 : ¬ Sorted [2, 1] := by
  intro h
  cases h with
  | cons _ _ _ hxy h' => omega

/-- Model: take a proof apart. Remove the head of a sorted list, and the rest is still sorted. -/
theorem sorted_tail (x : Nat) (xs : List Nat) (h : Sorted (x :: xs)) : Sorted xs := by
  cases h with
  | single => exact Sorted.nil
  | cons _ y rest hxy h' => exact h'

/-- Remove the first two elements of a sorted list, and the rest is still sorted. -/
theorem sorted_tail_tail (x y : Nat) (rest : List Nat) (h : Sorted (x :: y :: rest)) :
    Sorted rest := by
  -- >>> GAP g1 (core): ask which rule built `h`; then do the same with the proof it holds.
  cases h with
  | cons _ _ _ hxy h' =>
    cases h' with
    | single => exact Sorted.nil
    | cons _ z rest' hyz h'' => exact h''
  -- <<< GAP g1

/-- In a sorted list, the first element is at most the second. -/
theorem sorted_head_le (x y : Nat) (rest : List Nat) (h : Sorted (x :: y :: rest)) : x ≤ y := by
  -- >>> GAP g2 (core): ask which rule built `h`, and look at what that rule needed.
  cases h with
  | cons _ _ _ hxy h' => exact hxy
  -- <<< GAP g2

/-- Witness: `sorted_tail_tail` applied to the derivation `sorted_125`. -/
theorem sorted_tail_tail_witness : Sorted [5] := sorted_tail_tail 1 2 [5] sorted_125

/-- Witness: `sorted_head_le` applied to the derivation `sorted_125`. -/
theorem sorted_head_le_witness : 1 ≤ 2 := sorted_head_le 1 2 [5] sorted_125

end SortedTail
