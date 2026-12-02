-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Nat.Prime.Basic
/-!
# NoNumberHasAllPrimes
AI item 33-ai1. A nonzero number is not divisible by every prime. The file imports one module,
`Mathlib.Data.Nat.Prime.Basic`, and the library's own infinitude theorem is not in it. Which prime
fails to divide `m`, and how do you find it?
-/
namespace NoNumberHasAllPrimes

/-- No nonzero number is divisible by every prime. -/
theorem not_all_primes_divide (m : ℕ) (hm : m ≠ 0) : ¬ ∀ p, Nat.Prime p → p ∣ m := by
  -- >>> GAP g1 (ai): prove it with the argument of lesson 33-03.
  intro h
  have hp : Nat.Prime (Nat.minFac (m + 1)) := Nat.minFac_prime (by omega)
  have h1 := h (Nat.minFac (m + 1)) hp
  have h2 := (Nat.dvd_add_right h1).mp (Nat.minFac_dvd (m + 1))
  exact hp.ne_one (Nat.dvd_one.mp h2)
  -- <<< GAP g1

/-- Course check, not part of the assistant's task: the theorem at 30030, the product of the
first six primes. Some prime does not divide it. -/
theorem not_all_primes_divide_witness : ¬ ∀ p, Nat.Prime p → p ∣ 30030 :=
  not_all_primes_divide 30030 (by decide)

end NoNumberHasAllPrimes
