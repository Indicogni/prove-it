-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.Tactic.NormNum.Prime
/-!
# MissingZeroFix
Read-the-state item 33-05-st. `demos/MissingZeroAttempt.lean` holds a teammate's proof of Fermat's
exponent that rewrites with the library's Fermat lemma straight away and stops at a `sorry`. Here
the proof first splits on the case the teammate skipped. Their rewrite is supplied, unchanged, for
the other case.
-/
namespace MissingZeroFix

/-- Fermat's exponent: in `ZMod p`, for a prime `p`, the power `k * (p - 1) + 1` gives `m` back. -/
theorem pow_mul_sub_one_add_one {p : ℕ} [Fact (Nat.Prime p)] (m : ZMod p) (k : ℕ) :
    m ^ (k * (p - 1) + 1) = m := by
  by_cases hm : m = 0
  · -- the case the teammate's rewrite cannot handle
    -- >>> GAP g1 (read-state): prove the claim in this case.
    rw [hm, zero_pow (by omega)]
    -- <<< GAP g1
  · -- the teammate's rewrite, now with the hypothesis it needs
    rw [pow_succ, pow_mul', ZMod.pow_card_sub_one_eq_one hm, one_pow, one_mul]

/-- `pow_mul_sub_one_add_one` applied at `p = 59`, with an instance saying `59` is prime, to the
message `0` and the exponent of the toy key. -/
theorem pow_mul_sub_one_add_one_witness : (0 : ZMod 59) ^ (508 * (59 - 1) + 1) = 0 :=
  @pow_mul_sub_one_add_one 59 ⟨by norm_num⟩ 0 508

end MissingZeroFix
