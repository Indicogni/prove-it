-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SortedRules
`Sorted` from chapter 08, as the first half of what a sort must promise. Build a proof that
`[1, 3, 3, 7]` is sorted, show that `[1, 4, 2]` is not, and prove that `3` is in `[1, 3]`. The file
says nothing about any sorting function.
-/
namespace SortedRules

/-- `Sorted xs`: the list is in non-decreasing order. Three rules build every proof of it. -/
inductive Sorted : List Nat → Prop
  | nil : Sorted []
  | single (x : Nat) : Sorted [x]
  | cons (x y : Nat) (rest : List Nat) : x ≤ y → Sorted (y :: rest) → Sorted (x :: y :: rest)

/-- `[1, 3, 3, 7]` is sorted. Which rule can conclude it, and what does that rule ask for? -/
theorem sorted_1337 : Sorted [1, 3, 3, 7] := by
  apply Sorted.cons -- @at d1
  · omega -- @at d2
  · apply Sorted.cons -- @at d3
    · omega -- @at d4
    · apply Sorted.cons -- @at d5
      · omega -- @at d6
      · exact Sorted.single 7 -- @at d7

/-- `[1, 4, 2]` is not sorted. Which rule could have built a proof of it, and where does that
proof break? -/
theorem not_sorted_142 : ¬ Sorted [1, 4, 2] := by
  intro h -- @at n1
  cases h -- @at n2
  next _ hrest => -- @at n3
    cases hrest -- @at n4
    next h42 _ => omega -- @at n5

/-- `3` is in `[1, 3]`. `∈` looks at a list one element at a time: which element is it? -/
theorem three_mem : 3 ∈ [1, 3] := by
  rw [List.mem_cons] -- @at m1
  right -- @at m2
  rw [List.mem_cons] -- @at m3
  left -- @at m4
  rfl -- @at m5

end SortedRules
