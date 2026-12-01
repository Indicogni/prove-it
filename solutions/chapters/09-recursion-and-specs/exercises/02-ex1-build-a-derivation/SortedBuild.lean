-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SortedBuild
Warm-up for lesson 09-02: build a proof that `[2, 4, 4, 9]` is sorted, show that `[2, 5, 4]` is
not, and prove that `4` is in `[2, 4, 9]` one element at a time. The first step of each proof is
supplied.
-/
namespace SortedBuild

/-- `Sorted xs`: the list is in non-decreasing order. Three rules build every proof of it. -/
inductive Sorted : List Nat → Prop
  | nil : Sorted []
  | single (x : Nat) : Sorted [x]
  | cons (x y : Nat) (rest : List Nat) : x ≤ y → Sorted (y :: rest) → Sorted (x :: y :: rest)

/-- `[2, 4, 4, 9]` is sorted, built from the rules. -/
theorem sorted_2449 : Sorted [2, 4, 4, 9] := by
  apply Sorted.cons
  · omega
  -- >>> GAP g1 (warm-up): keep applying rules until one element is left, then close it.
  · apply Sorted.cons
    · omega
    · apply Sorted.cons
      · omega
      · exact Sorted.single 9
  -- <<< GAP g1

/-- `[2, 5, 4]` is not sorted: no way of applying the rules ends at it. -/
theorem not_sorted_254 : ¬ Sorted [2, 5, 4] := by
  intro h
  cases h
  -- >>> GAP g2 (warm-up): name what the kept rule hands you, and ask the same about the rest.
  next _ hrest =>
    cases hrest
    next h54 _ => omega
  -- <<< GAP g2

/-- `4` is an element of `[2, 4, 9]`. -/
theorem four_mem : 4 ∈ [2, 4, 9] := by
  rw [List.mem_cons]
  -- >>> GAP g3 (warm-up): pick the side of the "or" that holds, and look one element further.
  right
  rw [List.mem_cons]
  left
  rfl
  -- <<< GAP g3

end SortedBuild
