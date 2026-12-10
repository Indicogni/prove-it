-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HandProof
An assistant's reply for exercise 45-01-ex2m: a proof by hand that two coprime divisors of `n`
multiply to a divisor of `n`.
-/
namespace HandProof

/-- Two coprime divisors of `n` multiply to a divisor of `n`. -/
theorem mul_dvd_of_coprime (a b n : Nat) (hab : Nat.Coprime a b) (ha : a ∣ n) (hb : b ∣ n) :
    a * b ∣ n := by
  obtain ⟨k, hk⟩ := ha
  have hbk : b ∣ k := by
    rw [hk] at hb
    exact hab.symm.dvd_of_dvd_mul_left hb
  obtain ⟨j, hj⟩ := hbk
  exact ⟨j, by omega⟩

end HandProof
