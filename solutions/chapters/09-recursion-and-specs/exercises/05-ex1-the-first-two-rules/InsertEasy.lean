-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# InsertEasy
Warm-up 09-05-ex1. `insert_sorted` by induction on the proof that `xs` is sorted: one case per
rule of `Sorted`. The case of the third rule, `cons`, is done. Finish the cases of the first two
rules, `nil` and `single`.
-/
namespace InsertEasy

/-- `Sorted xs`: the list is in non-decreasing order. Three rules build every proof of it. -/
inductive Sorted : List Nat → Prop
  | nil : Sorted []
  | single (x : Nat) : Sorted [x]
  | cons (x y : Nat) (rest : List Nat) : x ≤ y → Sorted (y :: rest) → Sorted (x :: y :: rest)

/-- Put `x` into a sorted list, before the first element that is at least `x`. -/
def insert (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: insert x ys

/-- Inserting into a sorted list gives a sorted list. -/
theorem insert_sorted (x : Nat) (xs : List Nat) (h : Sorted xs) : Sorted (insert x xs) := by
  induction h
  case nil =>
    -- >>> GAP g1 (warm-up): prove that `insert x []` is sorted.
    exact Sorted.single x
    -- <<< GAP g1
  case single y =>
    unfold insert
    split
    case isTrue =>
      -- >>> GAP g2 (warm-up): `x ≤ y`, so `x` goes in front of `y`.
      exact Sorted.cons x y [] (by assumption) (Sorted.single y)
      -- <<< GAP g2
    case isFalse =>
      -- >>> GAP g3 (warm-up): `x ≤ y` is false, so `y` stays in front.
      rw [insert]
      exact Sorted.cons y x [] (by omega) (Sorted.single x)
      -- <<< GAP g3
  case cons y z rest hyz hs ih =>
    unfold insert
    split
    · exact Sorted.cons x y (z :: rest) (by assumption) (Sorted.cons y z rest hyz hs)
    · rw [insert] at ih
      rw [insert]
      split
      · split at ih
        · exact Sorted.cons y x (z :: rest) (by omega) ih
        · omega
      · split at ih
        · omega
        · exact Sorted.cons y z (insert x rest) hyz ih

/-- Witness: `insert_sorted` applied to a proof, built by the rules, that `[1, 3]` is sorted. -/
theorem insert_sorted_witness : Sorted (insert 2 [1, 3]) :=
  insert_sorted 2 [1, 3] (Sorted.cons 1 3 [] (by decide) (Sorted.single 3))

end InsertEasy
