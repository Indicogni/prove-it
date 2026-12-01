-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# InsertIfLeft
The hard case of `insert_sorted`, with one step left out. The proof unfolds `insert` in the
induction hypothesis and in the goal, splits the `if` of the goal, and hands `ih` to the rule
`Sorted.cons`. Does `split` on the goal also split the `if` inside `ih`?
-/
namespace InsertIfLeft

/-- `Sorted xs`: the list is in non-decreasing order. Three rules build every proof of it. -/
inductive Sorted : List Nat → Prop
  | nil : Sorted []
  | single (x : Nat) : Sorted [x]
  | cons (x y : Nat) (rest : List Nat) : x ≤ y → Sorted (y :: rest) → Sorted (x :: y :: rest)

/-- Put `x` into a sorted list, before the first element that is at least `x`. -/
def insert (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: insert x ys

theorem insert_sorted (x : Nat) (xs : List Nat) (h : Sorted xs) : Sorted (insert x xs) := by
  induction h
  case nil =>
    exact Sorted.single x
  case single y =>
    unfold insert
    split
    · exact Sorted.cons x y [] (by assumption) (Sorted.single y)
    · rw [insert]
      exact Sorted.cons y x [] (by omega) (Sorted.single x)
  case cons y z rest hyz hs ih =>
    unfold insert
    split
    · exact Sorted.cons x y (z :: rest) (by assumption) (Sorted.cons y z rest hyz hs)
    · rw [insert] at ih
      rw [insert]
      split -- @at f1
      · exact Sorted.cons y x (z :: rest) (by omega) ih -- @at f2
      · exact Sorted.cons y z (insert x rest) hyz ih -- @at f3

end InsertIfLeft
