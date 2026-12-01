-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ZeroSort
Warm-up for lesson 12-01. `zeroSort` returns as many zeros as its input has elements. Two
statements about it: one that it passes for every input, and the full `SortsTo`, which it fails.
The file says nothing about any other wrong sort.
-/
namespace ZeroSort

/-- `ys` is sorted: every element is at most every element after it. -/
def Sorted (ys : List Nat) : Prop := ys.Pairwise (· ≤ ·)

/-- `ys` is `xs` sorted: `ys` is ascending, has the same length as `xs`, and holds each value of
`xs` exactly as often as `xs` does. -/
def SortsTo (xs ys : List Nat) : Prop :=
  Sorted ys ∧ ys.length = xs.length ∧ ∀ x ∈ xs, ys.count x = xs.count x

/-- Always the empty list. -/
def mySort (_xs : List Nat) : List Nat := []

/-- As many zeros as `xs` has elements. -/
def zeroSort (xs : List Nat) : List Nat := List.replicate xs.length 0

/-- Worked: the empty list is sorted, so `mySort` passes "sorted" for every input. -/
theorem mySort_sorted (xs : List Nat) : Sorted (mySort xs) := by
  unfold Sorted mySort
  constructor

/-- Worked: the length clause rejects `mySort`. Assume the claim for every list, use it at `[1]`,
and look at what it says there. -/
theorem mySort_wrong_length : ¬ ∀ xs : List Nat, (mySort xs).length = xs.length := by
  intro h
  have h1 := h [1]
  contradiction

-- >>> GAP g1 (warm-up): zeroSort passes "sorted" and "same length" for every input.
theorem zeroSort_sorted_length (xs : List Nat) :
    Sorted (zeroSort xs) ∧ (zeroSort xs).length = xs.length := by
  unfold Sorted zeroSort
  simp
-- <<< GAP g1

-- >>> GAP g2 (warm-up): the full statement rejects zeroSort; one input is enough.
theorem zeroSort_not_sortsTo : ¬ ∀ xs : List Nat, SortsTo xs (zeroSort xs) := by
  intro h
  have h1 := h [1]
  unfold SortsTo Sorted at h1
  contradiction
-- <<< GAP g2

end ZeroSort
