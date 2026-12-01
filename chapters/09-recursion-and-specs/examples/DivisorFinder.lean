-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisorFinder
A divisor finder takes `n` and may return a divisor `d` of `n` with `1 < d < n`. Two promises it
can make: whatever it returns is right (soundness), and whenever such a divisor exists it returns
one (completeness). Which of them does a finder that never answers keep?
-/
namespace DivisorFinder

/-- Soundness: whatever `f` returns for `n` is a divisor of `n` strictly between `1` and `n`. -/
def IsSoundFinder (f : Nat → Option Nat) : Prop :=
  ∀ n d, f n = some d → 1 < d ∧ d < n ∧ d ∣ n

/-- Completeness: whenever `n` has a divisor strictly between `1` and `n`, `f n` is not `none`. -/
def IsCompleteFinder (f : Nat → Option Nat) : Prop :=
  ∀ n, (∃ d, 1 < d ∧ d < n ∧ d ∣ n) → f n ≠ none

/-- A finder that never answers. -/
def neverFinds (_ : Nat) : Option Nat := none

#eval neverFinds 12 -- @at out12

/-- Does `neverFinds` keep the first promise? What could go wrong with an answer it never gives? -/
theorem neverFinds_sound : IsSoundFinder neverFinds := by
  intro n d h -- @at s1
  cases h -- @at s2

/-- Does `neverFinds` keep the second promise? Which `n` has a divisor it fails to report? -/
theorem neverFinds_incomplete : ¬ IsCompleteFinder neverFinds := by
  intro h -- @at c1
  have h4 := h 4 ⟨2, by decide, by decide, by decide⟩ -- @at c2
  exact h4 (by rfl) -- @at c3

end DivisorFinder
