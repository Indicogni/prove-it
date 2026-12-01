-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AxiomsAfterError
The pull request of `HallucinatedLemma.lean` again, with the axiom list printed after the failed
proof. The proof does not elaborate. What does the axiom list say the theorem rests on?
-/
namespace AxiomsAfterError

/-- `ys` is sorted: every element is at most every element after it. -/
def Sorted (ys : List Nat) : Prop := ys.Pairwise (· ≤ ·)

/-- Insert `x` before the first element that is at least `x`. -/
def orderedInsert (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: orderedInsert x ys

/-- Insertion sort. -/
def insertionSort : List Nat → List Nat
  | [] => []
  | x :: xs => orderedInsert x (insertionSort xs)

theorem insertionSort_sorted (xs : List Nat) : Sorted (insertionSort xs) :=
  List.sorted_insertionSort xs

/-- info: 'AxiomsAfterError.insertionSort_sorted' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms insertionSort_sorted

end AxiomsAfterError
