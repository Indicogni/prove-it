-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.Factorial.Basic
import Mathlib.Data.Nat.Prime.Infinite
/-!
# Euclid
Selftest item for forbid-by-absence (AUTHORING §7.8): under these two imports
`Nat.minFac_prime` and `Nat.factorial_pos` exist and `Nat.exists_infinite_primes` does not.
-/
namespace Euclid

-- >>> GAP g1 (core): look at the smallest prime factor of `n ! + 1`.
theorem exists_prime_ge (n : ℕ) : ∃ p, n ≤ p ∧ Nat.Prime p := by
  obtain ⟨p, hp, hprime⟩ := Nat.exists_infinite_primes n
  exact ⟨p, hp, hprime⟩
-- <<< GAP g1

end Euclid
