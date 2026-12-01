-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RestateTheGoal
Core exercise (math) for lesson 11-06. Parity, written with two course definitions. `omega`
knows `%` and `∣`, but it does not look inside a definition of yours. Restate each goal in words
`omega` reads, then let it finish.
-/
namespace RestateTheGoal

/-- `n` is even: dividing by 2 leaves remainder 0. -/
def isEven (n : Nat) : Prop := n % 2 = 0

/-- `n` is odd: dividing by 2 leaves remainder 1. -/
def isOdd (n : Nat) : Prop := n % 2 = 1

/-- The number after an even number is odd. -/
theorem odd_succ_of_even (n : Nat) : isEven n → isOdd (n + 1) := by
  -- >>> GAP g1 (core): restate the whole goal, hypothesis included, then close it.
  show n % 2 = 0 → (n + 1) % 2 = 1
  omega
  -- <<< GAP g1

/-- Three more than an odd number is even. -/
theorem even_add_three_of_odd (n : Nat) : isOdd n → isEven (n + 3) := by
  -- >>> GAP g2 (core): restate the whole goal, hypothesis included, then close it.
  show n % 2 = 1 → (n + 3) % 2 = 0
  omega
  -- <<< GAP g2

/-- A number that 2 divides is even. -/
theorem even_of_two_dvd (n : Nat) : 2 ∣ n → isEven n := by
  -- >>> GAP g3 (core): restate the goal, then close it.
  show 2 ∣ n → n % 2 = 0
  omega
  -- <<< GAP g3

/-- The sum of two odd numbers is even. -/
theorem even_add_of_odd_of_odd (m n : Nat) : isOdd m → isOdd n → isEven (m + n) := by
  -- >>> GAP g4 (core): restate the whole goal, both hypotheses included, then close it.
  show m % 2 = 1 → n % 2 = 1 → (m + n) % 2 = 0
  omega
  -- <<< GAP g4

/-- Witness: 4 is even, so 5 is odd. -/
theorem odd_succ_of_even_witness : isOdd 5 :=
  odd_succ_of_even 4 rfl

/-- Witness: 5 is odd, so 8 is even. -/
theorem even_add_three_of_odd_witness : isEven 8 :=
  even_add_three_of_odd 5 rfl

/-- Witness: 2 divides 6, so 6 is even. -/
theorem even_of_two_dvd_witness : isEven 6 :=
  even_of_two_dvd 6 ⟨3, rfl⟩

/-- Witness: 3 and 5 are odd, so 8 is even. -/
theorem even_add_of_odd_of_odd_witness : isEven (3 + 5) :=
  even_add_of_odd_of_odd 3 5 rfl rfl

end RestateTheGoal
