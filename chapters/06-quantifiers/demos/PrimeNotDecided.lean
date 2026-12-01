-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PrimeNotDecided
A course definition of "prime": at least 2, and every divisor is 1 or the number itself. Is 9
prime? `decide` computes answers to questions about fixed numbers. Can it answer this one? And
once `show` has written the definition out in full, can it answer then?
-/
namespace PrimeNotDecided

/-- `n` is prime: `n` is at least 2 and its only divisors are 1 and `n`. -/
def IsPrime (n : Nat) : Prop := 2 ≤ n ∧ ∀ m, m ∣ n → m = 1 ∨ m = n

theorem nine_not_prime : ¬ IsPrime 9 := by
  decide

theorem nine_not_prime_unfolded : ¬ IsPrime 9 := by
  show ¬ (2 ≤ 9 ∧ ∀ m, m ∣ 9 → m = 1 ∨ m = 9)
  decide

end PrimeNotDecided
