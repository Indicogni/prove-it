-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LibraryHadIt
Core (math) for lesson 45-01. An assistant proved this fact about coprime divisors by hand: if `a`
and `b` share no common factor above 1 and each divides `n`, then `a * b` divides `n`. Its reply is
`audit/HandProof.lean`, and its last line fails. Ask the local search tools before you repair it.
-/
namespace LibraryHadIt

/-- Two coprime divisors of `n` multiply to a divisor of `n`. -/
theorem mul_dvd_of_coprime (a b n : Nat) (hab : Nat.Coprime a b) (ha : a ∣ n) (hb : b ∣ n) :
    a * b ∣ n := by
  -- >>> GAP g1 (core): a proof that builds on this pin.
  exact Nat.Coprime.mul_dvd_of_dvd_of_dvd hab ha hb
  -- <<< GAP g1

/-- Witness: `mul_dvd_of_coprime` at `a := 2`, `b := 3`, `n := 6`: 2 and 3 are coprime, and each
divides 6. -/
theorem mul_dvd_of_coprime_witness : 2 * 3 ∣ 6 :=
  mul_dvd_of_coprime 2 3 6 (by decide) ⟨3, rfl⟩ ⟨2, rfl⟩

end LibraryHadIt
