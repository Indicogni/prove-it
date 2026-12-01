-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FilterSpec
A filter keeps the elements of a list that pass a test `p`. Its spec has two halves: everything
it returns passes `p`, and everything in the input that passes `p` is returned. Which half does a
filter that returns nothing meet, and which half does a filter that returns everything meet?
-/
namespace FilterSpec

/-- Soundness: every element of the output passes the test. -/
def IsSoundFilter (p : Nat → Bool) (f : List Nat → List Nat) : Prop :=
  ∀ xs y, y ∈ f xs → p y = true

/-- Completeness: every element of the input that passes the test is in the output. -/
def IsCompleteFilter (p : Nat → Bool) (f : List Nat → List Nat) : Prop :=
  ∀ xs y, y ∈ xs → p y = true → y ∈ f xs

/-- A lazy filter: it returns nothing. -/
def dropAll (_ : List Nat) : List Nat := []

/-- Another lazy filter: it returns its input unchanged. -/
def keepAll (xs : List Nat) : List Nat := xs

/-- Does a filter that returns nothing break any promise about what it returns? -/
theorem dropAll_sound (p : Nat → Bool) : IsSoundFilter p dropAll := by
  intro xs y h -- @at f1
  cases h -- @at f2

/-- Does it keep the even number `2` from the list `[2]`? -/
theorem dropAll_incomplete : ¬ IsCompleteFilter (fun n => n % 2 == 0) dropAll := by
  intro h -- @at f3
  have h2 := h [2] 2 (by decide) (by decide) -- @at f4
  cases h2 -- @at f5

/-- A filter that returns its input keeps everything that passes. -/
theorem keepAll_complete (p : Nat → Bool) : IsCompleteFilter p keepAll := by
  intro xs y hy _ -- @at k1
  exact hy -- @at k2

/-- It also keeps what fails: `3` is odd, and it comes back. -/
theorem keepAll_unsound : ¬ IsSoundFilter (fun n => n % 2 == 0) keepAll := by
  intro h -- @at k3
  have h3 := h [3] 3 (by decide) -- @at k4
  cases h3 -- @at k5

end FilterSpec
