-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# NewPrimeEvals
Euclid's construction as a function: multiply the numbers in a list, add one, and take the
smallest factor above one. What does it return for the first six primes, for `[3, 5]`, for the
empty list and for a list that contains `0`? Which of the answers are primes missing from the
list?
-/
namespace NewPrimeEvals

/-- The smallest factor above `1` of the product of `ps`, plus one. -/
def newPrime (ps : List ℕ) : ℕ := Nat.minFac (ps.prod + 1)

#eval newPrime [2, 3, 5, 7, 11, 13] -- @at firstSix

#eval newPrime [3, 5] -- @at threeFive

#eval newPrime [] -- @at empty

#eval newPrime [0, 5] -- @at withZero

end NewPrimeEvals
