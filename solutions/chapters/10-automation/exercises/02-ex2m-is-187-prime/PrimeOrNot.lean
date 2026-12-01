-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PrimeOrNot
Core exercise (math lens) for lesson 10-02. The course's `Prime` is built from bounded checks,
so `decide` can evaluate it once the name is unfolded, as long as the evaluation fits within
Lean's limits. It leaves out every number not named here.
-/
namespace PrimeOrNot

/-- `p` is prime: at least 2, and no `m` with `2 ≤ m < p` divides `p`. -/
def Prime (p : Nat) : Prop := 2 ≤ p ∧ ∀ m < p, 2 ≤ m → ¬ m ∣ p

/-- Worked: 91 is not prime. -/
theorem not_prime_91 : ¬ Prime 91 := by
  unfold Prime
  decide

/-- The changed statement: 187 is not prime. -/
theorem not_prime_187 : ¬ Prime 187 := by
  -- >>> GAP g1 (core): 187 is not prime.
  intro h
  exact h.2 11 (by decide) (by decide) (by decide)
  -- <<< GAP g1

/-- 101 is prime. -/
theorem prime_101 : Prime 101 := by
  -- >>> GAP g2 (core): 101 is prime.
  unfold Prime
  decide
  -- <<< GAP g2

end PrimeOrNot
