-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RevAccLength
Warm-up for lesson 08-04. The fast reverse `revAcc` moves every element of `xs` onto the
accumulator, so the result is as long as both lists together. The induction already generalizes
`acc`, and the base case is done; the step case is yours. It says nothing about the order of the
elements.
-/
namespace RevAccLength

/-- The number of elements: none in `[]`, one more than the rest in `x :: rest`. -/
def length {α : Type} : List α → Nat
  | [] => 0
  | _ :: rest => length rest + 1

/-- Reverse with an accumulator: move each element onto the front of `acc`. -/
def revAcc {α : Type} : List α → List α → List α
  | [], acc => acc
  | x :: rest, acc => revAcc rest (x :: acc)

/-- The fast reverse keeps every element: its length is the length of `xs` plus that of `acc`. -/
theorem length_revAcc {α : Type} (xs acc : List α) :
    length (revAcc xs acc) = length xs + length acc := by
  induction xs generalizing acc with
  | nil =>
    rw [revAcc, length]
    omega
  | cons x rest ih =>
    -- >>> GAP g1 (warm-up): open revAcc, use ih at the new accumulator, open length twice.
    rw [revAcc, ih, length, length]
    omega
    -- <<< GAP g1

end RevAccLength
