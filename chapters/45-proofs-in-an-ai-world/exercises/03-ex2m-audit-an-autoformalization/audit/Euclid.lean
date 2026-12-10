-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Euclid
Euclid's theorem, formalized from your sentence "for every natural number n there is a prime larger
than n". The statement only: the proof comes next.
-/
namespace Euclid

/-- `p` is prime: it is at least 2, and its only divisors are 1 and `p`. -/
def IsPrime (p : Nat) : Prop := 2 ≤ p ∧ ∀ d, d ∣ p → d = 1 ∨ d = p

/-- Euclid: there are primes as large as you like. -/
theorem exists_prime_above : ∃ p : Nat, IsPrime p ∧ ∀ n : Nat, n < p := sorry

end Euclid
