-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SortedRules
"Sorted" as rules. `Sorted` has three rules: the empty list, a list of one element, and a new
head placed in front of a sorted list whose first element is at least as large. Build a proof,
take one apart, and refute one. The file says nothing about any sorting function; chapter 09
uses these rules to say what a sort must do.
-/
namespace SortedRules

/-- A list of numbers in non-decreasing order (each element at most the next), as rules: the
empty list is sorted; a list of one element is sorted; and `x :: y :: rest` is sorted when
`x ≤ y` and `y :: rest` is sorted. -/
inductive Sorted : List Nat → Prop where
  | nil : Sorted []
  | single (x : Nat) : Sorted [x]
  | cons (x y : Nat) (rest : List Nat) (hxy : x ≤ y) (h : Sorted (y :: rest)) :
      Sorted (x :: y :: rest)

/-- `[1, 2, 5]` is sorted. Which rule concludes it, and what does that rule ask for? -/
theorem sorted_125 : Sorted [1, 2, 5] := by
  apply Sorted.cons -- @at r1 -- @choice
  · omega -- @at r2 -- @safe
  · apply Sorted.cons -- @at r3 -- @choice
    · omega -- @at r4 -- @safe
    · exact Sorted.single 5 -- @at r5 -- @safe

/-- Remove the head of a sorted list, and the rest is still sorted. Which rules could have built
`h`? -/
theorem sorted_tail (x : Nat) (xs : List Nat) (h : Sorted (x :: xs)) : Sorted xs := by
  cases h with -- @at t1 -- @safe
  | single => exact Sorted.nil -- @at t2 -- @safe
  | cons _ y rest hxy h' => exact h' -- @at t3 -- @safe

/-- `[2, 1]` is not sorted. Which rule could have built a proof of `Sorted [2, 1]`, and what
would it need? -/
theorem not_sorted_21 : ¬ Sorted [2, 1] := by
  intro h -- @at u1 -- @safe
  cases h with -- @at u2 -- @safe
  | cons _ _ _ hxy h' => omega -- @at u3 -- @safe

end SortedRules
