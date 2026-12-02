-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# MissingZeroAttempt
A teammate's attempt at Fermat's exponent, for the read-the-state item of lesson 33-05. They skip
the case split: one rewrite with the library's Fermat lemma, its hypothesis left as `?_` for later,
then a tidy-up. The proof stops at a `sorry`. Read the goals after each anchored line: after which
step could no tactic finish the proof any more?
-/
namespace MissingZeroAttempt

theorem pow_mul_sub_one_add_one {p : ℕ} [Fact (Nat.Prime p)] (m : ZMod p) (k : ℕ) :
    m ^ (k * (p - 1) + 1) = m := by
  rw [pow_succ, pow_mul', ZMod.pow_card_sub_one_eq_one ?_] -- @at z1
  rw [one_pow, one_mul] -- @at z2
  sorry

end MissingZeroAttempt
