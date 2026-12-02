-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EquivalentInsert
`orderedInsert` puts `x` before the first element that is at least `x`. `insertLt` is a wrong
version with one change: `x ≤ y` became `x < y`, so `x` goes after the elements equal to it.
Do the two ever return different lists? On which kind of list?
-/
namespace EquivalentInsert

/-- `ys` is sorted: every element is at most every element after it. -/
def Sorted (ys : List Nat) : Prop := ys.Pairwise (· ≤ ·)

/-- Insert `x` before the first element that is at least `x`. -/
def orderedInsert (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: orderedInsert x ys

/-- The changed version: `<` in place of `≤`. -/
def insertLt (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x < y then x :: y :: ys else y :: insertLt x ys

#eval (orderedInsert 2 [1, 2, 3], insertLt 2 [1, 2, 3]) -- @at sortedPair

#eval (orderedInsert 3 [3, 1], insertLt 3 [3, 1]) -- @at unsortedPair

/-- Inserting a value that is at most every element puts it at the front. -/
theorem orderedInsert_front (x : Nat) (ys : List Nat) (h : ∀ z ∈ ys, x ≤ z) :
    orderedInsert x ys = x :: ys := by
  cases ys with
  | nil => simp [orderedInsert]
  | cons y ys => simp [orderedInsert, h y (by simp)]

/-- On every sorted list, the changed version returns the same list. -/
theorem insertLt_eq_on_sorted (x : Nat) (ys : List Nat) (h : Sorted ys) :
    insertLt x ys = orderedInsert x ys := by
  induction ys with
  | nil => simp [insertLt, orderedInsert]
  | cons y ys ih =>
    unfold Sorted at h
    simp only [List.pairwise_cons] at h
    obtain ⟨hy, hys⟩ := h
    by_cases hlt : x < y
    · simp [insertLt, orderedInsert, hlt, Nat.le_of_lt hlt]
    · by_cases heq : x = y
      · rw [← heq] at hy ⊢
        simp [insertLt, orderedInsert, ih hys, orderedInsert_front x ys hy]
      · have hgt : ¬ x ≤ y := by omega
        simp [insertLt, orderedInsert, hlt, hgt, ih hys]

/-- On one unsorted list, the two differ. -/
theorem insertLt_ne_unsorted : insertLt 3 [3, 1] ≠ orderedInsert 3 [3, 1] := by
  decide

end EquivalentInsert
