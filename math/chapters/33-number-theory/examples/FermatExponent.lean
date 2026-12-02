-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# FermatExponent
Fermat's exponent: in the integers modulo a prime `p`, raise `m` to the power `k * (p - 1) + 1`.
The library's Fermat lemma asks for `m ≠ 0`, but this statement has no such hypothesis. Is it true
for `m = 0` too, and which step of the proof handles that case?
-/
namespace FermatExponent

/-- Fermat's exponent: in `ZMod p`, for a prime `p`, the power `k * (p - 1) + 1` gives `m` back.
The statement covers every `m` and every `k`. -/
theorem pow_mul_sub_one_add_one {p : ℕ} [Fact (Nat.Prime p)] (m : ZMod p) (k : ℕ) :
    m ^ (k * (p - 1) + 1) = m := by
  by_cases hm : m = 0 -- @at f1
  · rw [hm] -- @at f2
    rw [zero_pow (by omega)] -- @at f3
  · rw [pow_succ] -- @at f4
    rw [pow_mul'] -- @at f5
    rw [ZMod.pow_card_sub_one_eq_one hm] -- @at f6
    rw [one_pow, one_mul] -- @at f7

end FermatExponent
