-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# FermatNeedsFact
Fermat's little theorem for the prime `59`, by the library's lemma, applied directly. `59` is
prime, and the lemma is about primes. Does Lean accept the proof?
-/
namespace FermatNeedsFact

theorem pow_58_eq_one (a : ZMod 59) (ha : a ≠ 0) : a ^ 58 = 1 :=
  ZMod.pow_card_sub_one_eq_one ha

end FermatNeedsFact
