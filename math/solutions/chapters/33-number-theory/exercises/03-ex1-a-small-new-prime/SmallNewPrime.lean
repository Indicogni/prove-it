-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Nat.Prime.Basic
/-!
# SmallNewPrime
Warm-up for lesson 33-03. The prime that divides nothing given is supplied as a model: a prime
that does not divide a nonzero `m`. Adapt it to say more: the prime is also at most `m + 1`. How
far above `m` can the prime be? Natural numbers only; nothing here counts primes.
-/
namespace SmallNewPrime

/-- A model to adapt: some prime does not divide the nonzero number `m`. -/
theorem exists_prime_not_dvd (m : ℕ) (hm : m ≠ 0) : ∃ p, Nat.Prime p ∧ ¬ p ∣ m := by
  have hp : Nat.Prime (Nat.minFac (m + 1)) := Nat.minFac_prime (by omega)
  refine ⟨Nat.minFac (m + 1), hp, ?_⟩
  intro hdvd
  have h1 : Nat.minFac (m + 1) ∣ 1 := (Nat.dvd_add_right hdvd).mp (Nat.minFac_dvd (m + 1))
  exact hp.ne_one (Nat.dvd_one.mp h1)

/-- Some prime does not divide the nonzero number `m`, and it is at most `m + 1`. -/
theorem exists_prime_not_dvd_le (m : ℕ) (hm : m ≠ 0) :
    ∃ p, Nat.Prime p ∧ ¬ p ∣ m ∧ p ≤ m + 1 := by
  -- >>> GAP g1 (warm-up): adapt the model; the same prime, with one more fact about its size.
  have hp : Nat.Prime (Nat.minFac (m + 1)) := Nat.minFac_prime (by omega)
  refine ⟨Nat.minFac (m + 1), hp, ?_, Nat.minFac_le (by omega)⟩
  intro hdvd
  have h1 : Nat.minFac (m + 1) ∣ 1 := (Nat.dvd_add_right hdvd).mp (Nat.minFac_dvd (m + 1))
  exact hp.ne_one (Nat.dvd_one.mp h1)
  -- <<< GAP g1

/-- `exists_prime_not_dvd_le` applied at 30030, the product of the first six primes. -/
theorem exists_prime_not_dvd_le_witness : ∃ p, Nat.Prime p ∧ ¬ p ∣ 30030 ∧ p ≤ 30030 + 1 :=
  exists_prime_not_dvd_le 30030 (by decide)

end SmallNewPrime
