-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AuditSteps
Two pull requests, a sorting PR and a divisibility PR, with the checks a reviewer adds while
auditing them. For each PR: what does its statement say, which wrong answer does it let through,
can its hypotheses hold, and where could a junk value hide?
-/
namespace AuditSteps

/-- `ys` is sorted: every element is at most every element after it. -/
def Sorted (ys : List Nat) : Prop := ys.Pairwise (· ≤ ·)

/-- `ys` is `xs` sorted: ascending, same length, and each value of `xs` as often as in `xs`. -/
def SortsTo (xs ys : List Nat) : Prop :=
  Sorted ys ∧ ys.length = xs.length ∧ ∀ x ∈ xs, ys.count x = xs.count x

/-! ## The sorting PR -/

/-- Insert `x` before the first element that is at least `x`. -/
def orderedInsert (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: orderedInsert x ys

/-- Insertion sort. -/
def insertionSort : List Nat → List Nat
  | [] => []
  | x :: xs => orderedInsert x (insertionSort xs)

/-- The PR's theorem: insertion sort sorts the running input. -/
theorem insertionSort_running : SortsTo [3, 1, 2, 1] (insertionSort [3, 1, 2, 1]) := by
  unfold SortsTo Sorted
  decide

/-- A wrong sort the reviewer tries: it returns the same list, whatever the input. -/
def runningSort (_xs : List Nat) : List Nat := [1, 1, 2, 3]

#eval runningSort [2, 1] -- @at runningOut

/-- The PR's statement, asked of the wrong sort: it holds. -/
theorem runningSort_running : SortsTo [3, 1, 2, 1] (runningSort [3, 1, 2, 1]) := by
  unfold SortsTo Sorted
  decide

/-- The agreed statement, "for every input", asked of the wrong sort: it fails at `[2, 1]`. -/
theorem runningSort_not_sorts : ¬ ∀ xs : List Nat, SortsTo xs (runningSort xs) := by
  intro h
  have h1 := h [2, 1] -- @at k1
  unfold SortsTo Sorted runningSort at h1 -- @at k2
  contradiction -- @at k3

/-! ## The divisibility PR -/

/-- The PR's theorem: if 3 divides `a` and `b`, it divides `a - b`. -/
theorem three_dvd_sub (a b : Nat) (ha : 3 ∣ a) (hb : 3 ∣ b) : 3 ∣ a - b := by
  omega

/-- A witness: `a = 9` and `b = 3` meet both hypotheses. -/
theorem three_dvd_sub_witness : 3 ∣ 9 - 3 :=
  three_dvd_sub 9 3 (by decide) (by decide)

#eval (3 : Nat) - 9 -- @at junkSub

/-- At a junk input the statement still holds, because 3 divides the junk value 0. -/
theorem three_dvd_sub_junk : 3 ∣ 3 - 9 :=
  three_dvd_sub 3 9 (by decide) (by decide)

end AuditSteps
