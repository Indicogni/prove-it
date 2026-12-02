-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Nat.Prime.Basic
/-!
# QuantifierOrderPrimes
Lesson 33-03, commit a. One of the candidate statements puts `∃ p` in front of `∀ n`. Can a single
number `p` be larger than every `n`, itself included?
-/
namespace QuantifierOrderPrimes

/-- No single prime is larger than every natural number. -/
theorem no_prime_beats_every_n : ¬ ∃ p, ∀ n, n < p ∧ Nat.Prime p := by
  intro h
  obtain ⟨p, hp⟩ := h
  have hlt : p < p := (hp p).1
  omega

end QuantifierOrderPrimes
