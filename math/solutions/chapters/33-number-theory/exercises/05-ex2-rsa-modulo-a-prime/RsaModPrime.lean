-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.Tactic.NormNum.Prime
/-!
# RsaModPrime
Core item for lesson 33-05: RSA decryption, modulo one prime. If `e * d` leaves remainder 1 on
division by `p - 1`, does raising to `e` and then to `d` give every element of `ZMod p` back, `0`
included? This is about one prime; the toy key's modulus has two.
-/
namespace RsaModPrime

-- >>> GAP helpers (core): lemmas of your own, if you want them.
-- <<< GAP helpers

/-- Fermat's exponent, lesson 33-05's worked theorem, supplied with its proof: in `ZMod p`, for a
prime `p`, the power `k * (p - 1) + 1` gives every `m` back, `0` included. -/
theorem pow_mul_sub_one_add_one {p : ℕ} [Fact (Nat.Prime p)] (m : ZMod p) (k : ℕ) :
    m ^ (k * (p - 1) + 1) = m := by
  by_cases hm : m = 0
  · rw [hm, zero_pow (by omega)]
  · rw [pow_succ, pow_mul', ZMod.pow_card_sub_one_eq_one hm, one_pow, one_mul]

/-- RSA modulo a prime `p`: when `p - 1` divides `e * d - 1` and `e * d` is not zero, raising to
`e` and then to `d` gives every `m` in `ZMod p` back. `hpos` matters because subtraction on ℕ
stops at zero: if `e * d` were 0, then `e * d - 1` would be 0, which every number divides. -/
theorem rsa_mod_prime {p : ℕ} [Fact (Nat.Prime p)] (e d : ℕ) (hed : p - 1 ∣ e * d - 1)
    (hpos : 0 < e * d) (m : ZMod p) : (m ^ e) ^ d = m := by
  -- >>> GAP g1 (core): turn `hed` and `hpos` into an equation for `e * d`, then use Fermat's exponent.
  obtain ⟨k, hk⟩ := hed
  have hk' : e * d = k * (p - 1) + 1 := by
    rw [Nat.mul_comm k]
    omega
  rw [← pow_mul, hk']
  exact pow_mul_sub_one_add_one m k
  -- <<< GAP g1

/-- `rsa_mod_prime` applied to the toy key modulo `59`: `e = 5`, `d = 5893`, so `e * d - 1` is
`29464`, which is `58 * 508`; with an instance saying `59` is prime. -/
theorem rsa_mod_prime_witness : ((2 : ZMod 59) ^ 5) ^ 5893 = 2 :=
  @rsa_mod_prime 59 ⟨by norm_num⟩ 5 5893 (by norm_num) (by norm_num) 2

end RsaModPrime
