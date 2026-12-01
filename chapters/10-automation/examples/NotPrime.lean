-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NotPrime
Lesson 10-02's math example, "is 91 prime?". The course's own `Prime`, two ways: `decide`
evaluates every bounded check for 91, and for 221, where evaluation runs out of room, a proof
names one divisor. It leaves out every number other than these two.
-/
namespace NotPrime

/-- `p` is prime: at least 2, and no `m` with `2 ≤ m < p` divides `p`. -/
def Prime (p : Nat) : Prop := 2 ≤ p ∧ ∀ m < p, 2 ≤ m → ¬ m ∣ p

/-- 91 is not prime, with the definition unfolded and every check evaluated. -/
theorem not_prime_91 : ¬ Prime 91 := by
  unfold Prime -- @at n1
  decide -- @at n2

/-- 221 is not prime, by naming a divisor. -/
theorem not_prime_221 : ¬ Prime 221 := by
  intro h -- @at n3
  exact h.2 13 (by decide) (by decide) (by decide) -- @at n4

/-- The same proof in two steps. What does `hno` say once two of the three checks are given? -/
theorem not_prime_221_steps : ¬ Prime 221 := by
  intro h -- @at q1
  have hno := h.2 13 (by decide) (by decide) -- @at q2
  exact hno (by decide) -- @at q3

end NotPrime
