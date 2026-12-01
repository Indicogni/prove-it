-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LadderSteps
Lesson 12-05: insertion sort keeps the length of its input. A helper about `orderedInsert`, then the
main theorem by induction, one rewrite per line. The helper's proof is `sorry`. Step through the
main proof: at which step does the helper come in, and does Lean warn at that step?
-/
namespace LadderSteps

/-- Insert `x` before the first element that is at least `x`. -/
def orderedInsert (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: orderedInsert x ys

/-- Insertion sort. -/
def insertionSort : List Nat → List Nat
  | [] => []
  | x :: xs => orderedInsert x (insertionSort xs)

/-- The helper: inserting one value adds one to the length. Its proof is missing. -/
theorem orderedInsert_length (x : Nat) (ys : List Nat) :
    (orderedInsert x ys).length = ys.length + 1 := by
  sorry

/-- The main theorem: insertion sort keeps the length of its input. -/
theorem insertionSort_length (xs : List Nat) : (insertionSort xs).length = xs.length := by
  induction xs with -- @at r1
  | nil =>
    rw [insertionSort] -- @at r2
  | cons x xs ih =>
    rw [insertionSort] -- @at r3
    rw [orderedInsert_length] -- @at r4
    rw [ih] -- @at r5
    simp -- @at r6

end LadderSteps
