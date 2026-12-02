-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Nat.Prime.Basic
/-!
# ConstructionFix
Read-the-state item for lesson 33-03. `demos/WrongConstructionAttempt.lean` tries this statement
with the smallest factor of `m` and gets stuck. Here you prove the same statement. Which number's
smallest factor gives a prime that cannot divide `m`?
-/
namespace ConstructionFix

/-- Every nonzero natural number has a prime that does not divide it. -/
theorem prime_not_dvd_of_ne_zero : ∀ m : ℕ, m ≠ 0 → ∃ p, Nat.Prime p ∧ ¬ p ∣ m := by
  -- >>> GAP g1 (read-state): take `m`, then offer a prime that cannot divide it.
  intro m hm
  have hp : Nat.Prime (Nat.minFac (m + 1)) := Nat.minFac_prime (by omega)
  refine ⟨Nat.minFac (m + 1), hp, ?_⟩
  intro hdvd
  have h1 : Nat.minFac (m + 1) ∣ 1 := (Nat.dvd_add_right hdvd).mp (Nat.minFac_dvd (m + 1))
  exact hp.ne_one (Nat.dvd_one.mp h1)
  -- <<< GAP g1

/-- `prime_not_dvd_of_ne_zero` applied at 30030, the product of the first six primes. -/
theorem prime_not_dvd_of_ne_zero_witness : ∃ p, Nat.Prime p ∧ ¬ p ∣ 30030 :=
  prime_not_dvd_of_ne_zero 30030 (by decide)

end ConstructionFix
