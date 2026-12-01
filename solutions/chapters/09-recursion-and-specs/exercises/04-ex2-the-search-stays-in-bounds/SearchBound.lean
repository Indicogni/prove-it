-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SearchBound
Core exercise for lesson 09-04 (code). The bounded search `searchUpTo` from the lesson, with its
soundness proof complete: a found number has the property. Your statement is a different
promise about the same answer: a found number is never past the bound. Model your proof on
`searchUpTo_sound`. Neither theorem says that the search finds a number when one exists.
-/
namespace SearchBound

/-- What a bounded search can report. -/
inductive Search where
  | found (n : Nat)
  | exhausted
  | outOfFuel
  deriving Repr, DecidableEq

/-- Check `n`, `n + 1`, … up to `bound` for a number with `p`, taking at most `fuel` steps. -/
def searchUpTo (p : Nat → Bool) (bound : Nat) : Nat → Nat → Search
  | 0, _ => Search.outOfFuel
  | fuel + 1, n =>
    if bound < n then Search.exhausted
    else if p n then Search.found n
    else searchUpTo p bound fuel (n + 1)

/-- Does the square of `n` end in the digit 6? -/
def squareEndsIn6 (n : Nat) : Bool := n * n % 10 == 6

/-- The model: a number the search reports as found has the property. -/
theorem searchUpTo_sound (p : Nat → Bool) (bound fuel n m : Nat)
    (h : searchUpTo p bound fuel n = Search.found m) : p m = true := by
  induction fuel generalizing n
  next => cases h
  next fuel ih =>
    rw [searchUpTo] at h
    split at h
    · cases h
    · split at h
      · cases h
        assumption
      · exact ih (n + 1) h

/-- Your statement: a number the search reports as found is at most the bound. -/
theorem searchUpTo_le_bound (p : Nat → Bool) (bound fuel n m : Nat)
    (h : searchUpTo p bound fuel n = Search.found m) : m ≤ bound := by
  -- >>> GAP g1 (core): follow the model; one case now needs the test `bound < n` that it skipped.
  induction fuel generalizing n
  next => cases h
  next fuel ih =>
    rw [searchUpTo] at h
    split at h
    · cases h
    · split at h
      · cases h
        omega
      · exact ih (n + 1) h
  -- <<< GAP g1

/-- Witness: `searchUpTo_le_bound` applied to one real run, which finds 4 below the bound 30. -/
theorem searchUpTo_le_bound_witness : 4 ≤ 30 :=
  searchUpTo_le_bound squareEndsIn6 30 40 0 4 (by decide)

end SearchBound
