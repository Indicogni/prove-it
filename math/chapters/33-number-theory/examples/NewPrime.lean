-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# NewPrime
Lesson 33-03, the prime generator. A function that takes a list of numbers and returns a number:
multiply the list, add one, and return the smallest factor above one. Run it on a few lists. On
which inputs is the answer a prime that the list leaves out, and what must you promise about the
input for that to hold?
-/
namespace NewPrime

/-- Multiply the numbers of `ps`, add one, and return the smallest factor of the result above
`1`. -/
def newPrime (ps : List ℕ) : ℕ := Nat.minFac (ps.prod + 1)

#eval newPrime [2, 3, 5, 7, 11, 13] -- @at firstSix

#eval newPrime [3, 5] -- @at threeFive

#eval newPrime [0, 5] -- @at withZero

/-- Start from `[2]`, and `k` times append `newPrime` of the list built so far. -/
def generate : ℕ → List ℕ
  | 0 => [2]
  | k + 1 => generate k ++ [newPrime (generate k)]

#eval generate 7 -- @at mullin

/-- What the generator should promise: given a list of primes, it returns a prime that is not in
the list. This is a statement, written as a definition of a `Prop`; nothing in this file proves
it. -/
def NewPrimeSpec : Prop :=
  ∀ ps : List ℕ, (∀ p ∈ ps, Nat.Prime p) → Nat.Prime (newPrime ps) ∧ newPrime ps ∉ ps

end NewPrime
