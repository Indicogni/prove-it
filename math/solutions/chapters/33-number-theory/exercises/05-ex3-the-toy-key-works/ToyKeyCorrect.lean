-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.Tactic.NormNum.Prime
/-!
# ToyKeyCorrect
Stretch for lesson 33-05: the toy key works for every message. Encrypting with the exponent `5` and
decrypting with `5893` gives `m` back modulo `30031 = 59 * 509`, for every natural number `m`. The
statement says nothing about how hard the key is to break.
-/
namespace ToyKeyCorrect

-- >>> GAP helpers (stretch): lemmas of your own, if you want them.
-- <<< GAP helpers

/-- RSA modulo a prime, supplied as a statement (the Core of lesson 33-05): when
`e * d = k * (p - 1) + 1`, raising to `e` and then to `d` gives every `m` in `ZMod p` back. The
proof is yours; your Core proof fits here. -/
theorem rsa_mod_prime {p : ℕ} [Fact (Nat.Prime p)] (e d k : ℕ) (hed : e * d = k * (p - 1) + 1)
    (m : ZMod p) : (m ^ e) ^ d = m := by
  -- >>> GAP g1 (stretch): prove RSA modulo a prime once; the main proof uses it twice.
  rw [← pow_mul, hed]
  by_cases hm : m = 0
  · rw [hm, zero_pow (by omega)]
  · rw [pow_succ, pow_mul', ZMod.pow_card_sub_one_eq_one hm, one_pow, one_mul]
  -- <<< GAP g1

/-- `rsa_mod_prime` applied to the toy key modulo `59`: `e = 5`, `d = 5893`, `k = 508`, with an
instance saying `59` is prime. -/
theorem rsa_mod_prime_witness : ((2 : ZMod 59) ^ 5) ^ 5893 = 2 :=
  @rsa_mod_prime 59 ⟨by norm_num⟩ 5 5893 508 (by norm_num) 2

/-- The toy key works: for every natural number `m`, `(m ^ 5) ^ 5893` and `m` leave the same
remainder on division by `30031`. -/
theorem toy_rsa_correct (m : ℕ) : (m ^ 5) ^ 5893 ≡ m [MOD 30031] := by
  -- >>> GAP g2 (stretch): prove it modulo 59 and modulo 509, then combine the two.
  apply (Nat.modEq_and_modEq_iff_modEq_mul (by norm_num : Nat.Coprime 59 509)).mp
  constructor
  · have : Fact (Nat.Prime 59) := ⟨by norm_num⟩
    rw [← ZMod.natCast_eq_natCast_iff]
    push_cast
    exact rsa_mod_prime 5 5893 508 (by norm_num) (m : ZMod 59)
  · have : Fact (Nat.Prime 509) := ⟨by norm_num⟩
    rw [← ZMod.natCast_eq_natCast_iff]
    push_cast
    exact rsa_mod_prime 5 5893 58 (by norm_num) (m : ZMod 509)
  -- <<< GAP g2

end ToyKeyCorrect
