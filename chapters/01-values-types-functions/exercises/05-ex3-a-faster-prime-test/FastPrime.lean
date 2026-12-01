-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FastPrime
Stretch for lesson 01-05: chapter 00's `isPrime` tries every possible divisor of `n`, which is too
slow for large numbers. `isPrimeFast` tries divisors only up to a bound. You choose the bound;
hidden tests compare the two tests of primality on 0 to 1000 and run the fast one on a
thirteen-digit number.
-/
namespace FastPrime

/-- Chapter 00's test: `n` is prime when it is at least 2 and no number from 2 to n - 1 divides
it. It tries every candidate, so it takes about `n` steps. -/
def isPrime (n : Nat) : Bool := 2 ≤ n && ((List.range n).drop 2).all (fun d => n % d != 0)

/-- `sqrtFloor n` is the square root of `n`, rounded down: the largest `r` with `r * r ≤ n`. -/
def sqrtFloor (n : Nat) : Nat := Nat.sqrt n

/-- `noDivisorUpTo n k` is `true` when no number from 2 to `k` divides `n`. One line for 0, one
for 1 (no candidates), and one for each number after it, which uses the line before. -/
def noDivisorUpTo (n : Nat) : Nat → Bool
  | 0 => true
  | 1 => true
  | k + 1 => n % (k + 1) != 0 && noDivisorUpTo n k

/-- The largest divisor `isPrimeFast` needs to try for `n`. -/
def bound (n : Nat) : Nat :=
  -- >>> GAP g1 (stretch): the smallest bound that still finds a divisor of every composite n
  sorry -- GAP
  -- <<< GAP g1

/-- The fast test: `n` is at least 2 and no number from 2 to `bound n` divides it. -/
def isPrimeFast (n : Nat) : Bool := 2 ≤ n && noDivisorUpTo n (bound n)

end FastPrime
