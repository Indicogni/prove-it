-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DoubleSorted
Double every element of a sorted list. Is the result sorted? The proof asks which rule built the
proof that the input is sorted, and rebuilds the output with the same rule. The file says nothing
about maps that are not increasing.
-/
namespace DoubleSorted

/-- `Sorted xs`: the list is in non-decreasing order. Three rules build every proof of it. -/
inductive Sorted : List Nat → Prop
  | nil : Sorted []
  | single (x : Nat) : Sorted [x]
  | cons (x y : Nat) (rest : List Nat) : x ≤ y → Sorted (y :: rest) → Sorted (x :: y :: rest)

/-- Multiply every element by `2`. -/
def double : List Nat → List Nat
  | [] => []
  | x :: xs => (2 * x) :: double xs

#eval double [1, 3, 3, 7] -- @at run1

/-- Doubling keeps the order. Which rule rebuilds each case, and where does the arithmetic go? -/
theorem double_sorted (xs : List Nat) (h : Sorted xs) : Sorted (double xs) := by
  induction h with -- @at d1
  | nil => exact Sorted.nil -- @at d2
  | single x => exact Sorted.single (2 * x) -- @at d3
  | cons x y rest hxy hs ih => exact Sorted.cons (2 * x) (2 * y) (double rest) (by omega) ih -- @at d4

end DoubleSorted
