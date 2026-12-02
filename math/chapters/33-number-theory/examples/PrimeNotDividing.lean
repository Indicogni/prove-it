-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Nat.Prime.Basic
/-!
# PrimeNotDividing
Lesson 33-03, the prime that divides nothing given. Take a nonzero number `m`. Is there always a
prime that does not divide it? Which number would you factor to find one, and why must `m` be
nonzero? This file imports one Mathlib module, and the library's own theorems about infinitely
many primes are not in it.
-/
namespace PrimeNotDividing

/-- No nonzero natural number is divisible by every prime: some prime `p` does not divide `m`. -/
theorem exists_prime_not_dvd (m : ℕ) (hm : m ≠ 0) : ∃ p, Nat.Prime p ∧ ¬ p ∣ m := by
  have hp : Nat.Prime (Nat.minFac (m + 1)) := Nat.minFac_prime (by omega) -- @at s1 -- @safe
  refine ⟨Nat.minFac (m + 1), hp, ?_⟩ -- @at s2 -- @choice
  intro hdvd -- @at s3 -- @safe
  have h1 : Nat.minFac (m + 1) ∣ 1 := (Nat.dvd_add_right hdvd).mp (Nat.minFac_dvd (m + 1)) -- @at s4 -- @safe
  exact hp.ne_one (Nat.dvd_one.mp h1) -- @at s5 -- @safe

end PrimeNotDividing
