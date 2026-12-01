-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HeadSort
Core item for lesson 09-02, code lens. The model: `badSort` throws its input away, meets the
`Sorted` half of the sort specification and fails the permutation half. Your function keeps one
element. Which half does it meet?
-/
namespace HeadSort

open List

/-- `Sorted xs`: the list is in non-decreasing order. Three rules build every proof of it. -/
inductive Sorted : List Nat → Prop
  | nil : Sorted []
  | single (x : Nat) : Sorted [x]
  | cons (x y : Nat) (rest : List Nat) : x ≤ y → Sorted (y :: rest) → Sorted (x :: y :: rest)

/-- A "sort" that throws its input away. -/
def badSort (_ : List Nat) : List Nat := []

/-- A "sort" that keeps the first element and drops the rest. -/
def headSort : List Nat → List Nat
  | [] => []
  | x :: _ => [x]

/-- Model: every output of `badSort` is sorted. -/
theorem badSort_sorted (xs : List Nat) : Sorted (badSort xs) := Sorted.nil

/-- Model: the output of `badSort` on `[5]` is not a permutation of `[5]`. -/
theorem badSort_not_perm : ¬ (badSort [5] ~ [5]) := by
  decide

/-- Every output of `headSort` is sorted. -/
theorem headSort_sorted (xs : List Nat) : Sorted (headSort xs) := by
  -- >>> GAP g1 (core): one output has no element, the other has one; split on the shape of `xs`.
  cases xs
  next => exact Sorted.nil
  next x rest => exact Sorted.single x
  -- <<< GAP g1

/-- On `[2, 1]`, the output of `headSort` is not a permutation of the input. -/
theorem headSort_not_perm : ¬ (headSort [2, 1] ~ [2, 1]) := by
  -- >>> GAP g2 (core): show the output on `[2, 1]` is not a rearrangement of `[2, 1]`.
  decide
  -- <<< GAP g2

end HeadSort
