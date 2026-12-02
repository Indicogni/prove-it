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
  sorry -- GAP
  -- <<< GAP g1

/-- `prime_not_dvd_of_ne_zero` applied at 30030, the product of the first six primes. -/
theorem prime_not_dvd_of_ne_zero_witness : ∃ p, Nat.Prime p ∧ ¬ p ∣ 30030 :=
  prime_not_dvd_of_ne_zero 30030 (by decide)

end ConstructionFix
