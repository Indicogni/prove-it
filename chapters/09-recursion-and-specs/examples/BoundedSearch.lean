-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BoundedSearch
A search through the numbers from a start up to a bound, with a budget of steps (fuel), looking
for one that has a property `p`. It can report three things: it found one, it checked every
number up to the bound, or it ran out of fuel first. A second version reports `none` for both
kinds of failure. Which version can tell you that no number up to the bound has the property?
`searchUpTo_sound` proves one thing about the first version: is a found number right? Nothing here
says that the search ever finishes, or finds what exists.
-/
namespace BoundedSearch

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

/-- The same search with an `Option` result: `some n` when it finds `n`, `none` otherwise. -/
def searchBlind (p : Nat → Bool) (bound : Nat) : Nat → Nat → Option Nat
  | 0, _ => none
  | fuel + 1, n =>
    if bound < n then none
    else if p n then some n
    else searchBlind p bound fuel (n + 1)

/-- Does the square of `n` end in the digit 6? -/
def squareEndsIn6 (n : Nat) : Bool := n * n % 10 == 6

/-- Does the square of `n` end in the digit 7? -/
def squareEndsIn7 (n : Nat) : Bool := n * n % 10 == 7

#eval searchUpTo squareEndsIn6 30 40 0 -- @at found6

#eval searchUpTo squareEndsIn7 30 10 0 -- @at short7

#eval searchUpTo squareEndsIn7 30 40 0 -- @at long7

#eval searchBlind squareEndsIn7 30 10 0 -- @at blindShort7

#eval searchBlind squareEndsIn7 30 40 0 -- @at blindLong7

/-- Soundness: a number the search reports as found has the property. Which cases of the two
`if`s can produce `Search.found m` at all? -/
theorem searchUpTo_sound (p : Nat → Bool) (bound fuel n m : Nat)
    (h : searchUpTo p bound fuel n = Search.found m) : p m = true := by
  induction fuel generalizing n -- @at b1
  next => cases h -- @at b2
  next fuel ih =>
    rw [searchUpTo] at h -- @at b3
    split at h -- @at b4
    · cases h -- @at b5
    · split at h -- @at b6
      · cases h -- @at b7
        assumption -- @at b8
      · exact ih (n + 1) h -- @at b9

/-- A found number you can trust, from one run of the search. -/
example : squareEndsIn6 4 = true := searchUpTo_sound squareEndsIn6 30 40 0 4 (by decide)

end BoundedSearch
