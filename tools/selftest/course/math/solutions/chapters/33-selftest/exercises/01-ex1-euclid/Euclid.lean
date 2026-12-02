-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.Factorial.Basic
/-!
# Euclid
Selftest item for forbid-by-absence (AUTHORING §7.8): under these two imports
`Nat.minFac_prime` and `Nat.factorial_pos` exist and `Nat.exists_infinite_primes` does not.
-/
namespace Euclid

-- >>> GAP g1 (core): look at the smallest prime factor of `n ! + 1`.
theorem exists_prime_ge (n : ℕ) : ∃ p, n ≤ p ∧ Nat.Prime p := by
  have hpos : 0 < Nat.factorial n := Nat.factorial_pos n
  have hp : Nat.Prime (Nat.minFac (Nat.factorial n + 1)) := Nat.minFac_prime (by omega)
  refine ⟨Nat.minFac (Nat.factorial n + 1), ?_, hp⟩
  by_contra h
  have hle : Nat.minFac (Nat.factorial n + 1) ≤ n := by omega
  have h1 : Nat.minFac (Nat.factorial n + 1) ∣ Nat.factorial n := Nat.dvd_factorial (Nat.minFac_pos _) hle
  have h2 : Nat.minFac (Nat.factorial n + 1) ∣ 1 := (Nat.dvd_add_right h1).mp (Nat.minFac_dvd _)
  exact hp.one_lt.ne' (Nat.dvd_one.mp h2)
-- <<< GAP g1

end Euclid
