-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ContradictionNeedsUnfold
`contradiction` closed `mySort_wrong_length` in lesson 12-01: the hypothesis there said that the
empty list has length 1. Here the hypothesis says that `mySort` sorts `[1]`, in the words of the
definition `SortsTo`. Does `contradiction` see that it is false?
-/
namespace ContradictionNeedsUnfold

/-- `ys` is sorted: every element is at most every element after it. -/
def Sorted (ys : List Nat) : Prop := ys.Pairwise (· ≤ ·)

/-- `ys` is `xs` sorted: ascending, same length, and each value of `xs` as often as in `xs`. -/
def SortsTo (xs ys : List Nat) : Prop :=
  Sorted ys ∧ ys.length = xs.length ∧ ∀ x ∈ xs, ys.count x = xs.count x

/-- Always the empty list. -/
def mySort (_xs : List Nat) : List Nat := []

theorem mySort_not_sortsTo : ¬ ∀ xs : List Nat, SortsTo xs (mySort xs) := by
  intro h
  have h1 := h [1]
  contradiction

end ContradictionNeedsUnfold
