-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NotAllOddPrime
Core exercise (math) for lesson 06-06. Is every odd number above 1 prime? First show that 9 is
not prime, then prove the claim or refute it: prove exactly one slot of the pair. Primes use the
course's own definition, not a library one.
-/
namespace NotAllOddPrime

/-- `n` is prime: `n` is at least 2 and its only divisors are 1 and `n`. -/
def IsPrime (n : Nat) : Prop := 2 ≤ n ∧ ∀ m, m ∣ n → m = 1 ∨ m = n

/-- 9 is not prime. `decide` cannot check it (lesson 06-06), so the proof names a divisor. -/
theorem nine_not_prime : ¬ IsPrime 9 := by
  intro h
  -- >>> GAP g1 (core): use the divisor clause of h at a divisor of 9 that is neither 1 nor 9.
  obtain ⟨_, hdiv⟩ := h
  exact absurd (hdiv 3 (by decide)) (by decide)
  -- <<< GAP g1

/-- Claim: every odd number above 1 is prime. -/
theorem odd_prime : ∀ n : Nat, 1 < n → n % 2 = 1 → IsPrime n := by
  -- >>> GAP g2 (core): prove the claim, or leave this slot as shipped and refute it below.
  sorry -- GAP
  -- <<< GAP g2

/-- The claim, negated. -/
theorem odd_prime_neg : ¬ ∀ n : Nat, 1 < n → n % 2 = 1 → IsPrime n := by
  -- >>> GAP g3 (core): refute the claim, or leave this slot as shipped and prove it above.
  intro h
  exact nine_not_prime (h 9 (by decide) (by decide))
  -- <<< GAP g3

end NotAllOddPrime
