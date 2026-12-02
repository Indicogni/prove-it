-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Nat.Prime.Basic
/-!
# WrongConstructionAttempt
Lesson 33-03, read the proof state. A teammate wants to show that every nonzero number has a prime
that does not divide it. They took the number, offered the smallest factor of `m` as the prime,
split the goal with `refine`, and got stuck. Read the goals after each line that ends `-- @at …`.
Can any next line finish this proof?
-/
namespace WrongConstructionAttempt

theorem prime_not_dvd_of_ne_zero : ∀ m : ℕ, m ≠ 0 → ∃ p, Nat.Prime p ∧ ¬ p ∣ m := by
  intro m hm -- @at c1
  refine ⟨Nat.minFac m, ?_, ?_⟩ -- @at c2
  · sorry
  · intro hdvd -- @at c3
    sorry

end WrongConstructionAttempt
