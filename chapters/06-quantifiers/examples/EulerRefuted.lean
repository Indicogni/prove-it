-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EulerRefuted
Lesson 06-06's math example. Chapter 00 tested Euler's polynomial `n * n + n + 41` at forty
inputs and found a prime each time. Here the claim "it is prime at every input" is refuted as a
theorem. Primes use the course's own definition, not a library one.
-/
namespace EulerRefuted

/-- `n` is prime: `n` is at least 2 and its only divisors are 1 and `n`. -/
def IsPrime (n : Nat) : Prop := 2 ≤ n ∧ ∀ m, m ∣ n → m = 1 ∨ m = n

/-- Euler's polynomial from chapter 00. -/
def euler (n : Nat) : Nat := n * n + n + 41

/-- Euler's polynomial is not prime at every input. Which input breaks the claim, and which
divisor shows it? -/
theorem euler_not_always_prime : ¬ ∀ n : Nat, IsPrime (euler n) := by
  intro h -- @at s1 -- @safe
  obtain ⟨_, hdiv⟩ := h 40 -- @at s2 -- @safe
  exact absurd (hdiv 41 (by decide)) (by decide) -- @at s3 -- @safe

end EulerRefuted
