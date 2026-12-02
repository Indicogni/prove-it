-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SortStatements
Lesson 12-01: three tiers of a statement sieve for a sort, each clause finer than the last.
"Sorted" accepts the always-empty `mySort`. Does the length clause reject it, and on which input?
Does the counts clause reject `padSort`, which keeps sortedness and length? Step through each
proof and watch the hypothesis that carries the claim.
-/
namespace SortStatements

/-- `ys` is sorted: every element is at most every element after it. -/
def Sorted (ys : List Nat) : Prop := ys.Pairwise (· ≤ ·)

/-- `ys` is `xs` sorted: `ys` is ascending, has the same length as `xs`, and holds each value of
`xs` exactly as often as `xs` does. -/
def SortsTo (xs ys : List Nat) : Prop :=
  Sorted ys ∧ ys.length = xs.length ∧ ∀ x ∈ xs, ys.count x = xs.count x

/-- Always the empty list. -/
def mySort (_xs : List Nat) : List Nat := []

/-- Like `orderedInsert`, but a value that is already there is not inserted again. -/
def insertNoDup (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x < y then x :: y :: ys else if x = y then y :: ys else y :: insertNoDup x ys

/-- Sorts, and drops repeated values. -/
def dedupSort : List Nat → List Nat
  | [] => []
  | x :: xs => insertNoDup x (dedupSort xs)

/-- `dedupSort`, then padded with its last value until the length matches. -/
def padSort (xs : List Nat) : List Nat :=
  dedupSort xs ++ List.replicate (xs.length - (dedupSort xs).length) ((dedupSort xs).getLastD 0)

/-- Tier 1: "sorted" accepts `mySort` for every input. -/
theorem mySort_sorted (xs : List Nat) : Sorted (mySort xs) := by
  unfold Sorted mySort -- @at r1
  constructor -- @at r2

/-- Tier 2: the length clause rejects `mySort`. Which input does the proof pick? -/
theorem mySort_wrong_length : ¬ ∀ xs : List Nat, (mySort xs).length = xs.length := by
  intro h -- @at s1
  have h1 := h [1] -- @at s2
  contradiction -- @at s3

/-- The same kill against all of `SortsTo`: `contradiction` needs the definitions unfolded. -/
theorem mySort_not_sortsTo : ¬ ∀ xs : List Nat, SortsTo xs (mySort xs) := by
  intro h
  have h1 := h [1]
  unfold SortsTo Sorted at h1 -- @at u1
  contradiction

/-- Tier 3: `padSort` passes "sorted" and "same length" on `[1, 1, 2]`. -/
theorem padSort_sample_sorted_length :
    Sorted (padSort [1, 1, 2]) ∧ (padSort [1, 1, 2]).length = [1, 1, 2].length := by
  unfold Sorted -- @at p1
  decide -- @at p2

/-- Tier 3: the counts clause of `SortsTo` rejects `padSort` on the same input. -/
theorem padSort_not_sortsTo : ¬ SortsTo [1, 1, 2] (padSort [1, 1, 2]) := by
  unfold SortsTo Sorted -- @at k1
  decide -- @at k2

#eval padSort [1, 1, 2] -- @at padSmall

end SortStatements
