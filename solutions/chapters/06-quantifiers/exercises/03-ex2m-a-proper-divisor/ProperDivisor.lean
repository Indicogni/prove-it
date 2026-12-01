-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ProperDivisor
Core item for lesson 06-03, math lens. A number with a divisor other than 1 and itself is not
prime. The hypothesis is a box: some `d` divides `n`, and `d` is neither 1 nor `n`. The course
definition `IsPrime` is supplied; it is the same in every chapter 06 file that needs it.
-/
namespace ProperDivisor

/-- `n` is prime: `n` is at least 2 and its only divisors are 1 and `n`. -/
def IsPrime (n : Nat) : Prop := 2 ≤ n ∧ ∀ m, m ∣ n → m = 1 ∨ m = n

/-- A proper divisor rules out primality. The first two lines are supplied: `intro hp` assumes
`n` is prime, and `obtain` keeps its second half, `hdiv`, which speaks about every divisor. -/
theorem not_prime_of_proper_divisor (n : Nat) (h : ∃ d, d ∣ n ∧ d ≠ 1 ∧ d ≠ n) :
    ¬ IsPrime n := by
  intro hp
  obtain ⟨_, hdiv⟩ := hp
  -- >>> GAP g1 (core): the goal is False; open h, then use hdiv at its divisor.
  obtain ⟨d, hd, h1, hn⟩ := h
  rcases hdiv d hd with h' | h'
  · exact h1 h'
  · exact hn h'
  -- <<< GAP g1

/-- Witness: `not_prime_of_proper_divisor` at 9, with the box built from the divisor 3; one
`decide` for each of the three facts about 3. -/
theorem not_prime_of_proper_divisor_witness : ¬ IsPrime 9 :=
  not_prime_of_proper_divisor 9 ⟨3, by decide, by decide, by decide⟩

end ProperDivisor
