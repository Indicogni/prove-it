-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisorFacts
Gate 04 twin: six proofs about the divisors of natural numbers, with the same six shapes as the
primary gate. The library facts are `Nat.dvd_refl` (every number divides itself), `Nat.dvd_trans`
(divisibility passes along a chain), `Nat.le_of_dvd` (a divisor of a positive number is at most
it), `Nat.pos_of_dvd_of_pos` (a divisor of a positive number is positive), `Nat.dvd_add` (a common
divisor divides a sum) and `Nat.dvd_antisymm` (two numbers that divide each other are equal). On
`Nat`, `a ∣ b` means `b = a * k` for some natural number `k`
(`chapters/04-the-proof-state/demos/DvdMeaning.lean`): every number divides 0, and 0 divides only
0. The proofs use `∣` only through the library facts.
-/
namespace DivisorFacts

theorem refl_and_bounds (a b c : Nat) (hc : 0 < c) (hab : a ∣ b) (hbc : b ∣ c) :
    a ∣ a ∧ a ≤ c ∧ b ≤ c := by
  constructor
  · exact Nat.dvd_refl a
  · -- the second goal: a ≤ c ∧ b ≤ c
    constructor
    · -- the first goal of this split
      -- >>> GAP g1 (core): close the first goal of this split.
      apply Nat.le_of_dvd hc
      exact Nat.dvd_trans hab hbc
      -- <<< GAP g1
    · -- the second goal of this split
      -- >>> GAP g2 (core): close the second goal of this split.
      exact Nat.le_of_dvd hc hbc
      -- <<< GAP g2

theorem eq_backward (a b c : Nat) (hcarry : a ∣ c → c ∣ a) :
    a ∣ b → b ∣ c → a = c := by
  intro hab hbc
  -- >>> GAP g3 (core): work backward from a = c with apply, one step at a time.
  apply Nat.dvd_antisymm
  · apply Nat.dvd_trans hab
    assumption
  · apply hcarry
    apply Nat.dvd_trans hab
    assumption
  -- <<< GAP g3

theorem sum_forward (d a b c : Nat) (hpos : 0 < a + b + c) (hda : d ∣ a) (hdb : d ∣ b)
    (hdc : d ∣ c) : d ∣ a + b + c ∧ d ≤ a + b + c := by
  have hsum : d ∣ a + b + c := Nat.dvd_add (Nat.dvd_add hda hdb) hdc
  constructor
  · -- the first goal of the pair
    -- >>> GAP g4 (core): close this goal, using the named fact hsum.
    exact hsum
    -- <<< GAP g4
  · -- the second goal of the pair
    -- >>> GAP g5 (core): close this goal, using hsum again.
    exact Nat.le_of_dvd hpos hsum
    -- <<< GAP g5

theorem mutual_term (a b : Nat) (hb : 0 < b) (hab : a ∣ b) (hba : b ∣ a) :
    0 < a ∧ a = b :=
  -- >>> GAP g6 (core): write a term after `:=`, with no `by`.
  ⟨Nat.pos_of_dvd_of_pos hab hb, Nat.dvd_antisymm hab hba⟩
  -- <<< GAP g6

axiom dvd_through (a b n : Nat) : a ∣ b → b ∣ n → a ∣ n

theorem dvd_sum_now (a b c d : Nat) (hab : a ∣ b) (hb : b ∣ c + d) : a ∣ c + d := by
  -- >>> GAP g7 (core): prove a ∣ c + d; the teammate's split by the sum rule is stuck.
  exact dvd_through a b _ hab hb
  -- <<< GAP g7

theorem dvd_end_now (a b c d e : Nat) (hab : a ∣ b) (hbc : b ∣ c) (hcd : c ∣ d) (hed : e ∣ d) :
    a ∣ d := by
  -- >>> GAP g8 (core): prove a ∣ d; the teammate's route through e is stuck.
  suffices hac : a ∣ c by exact Nat.dvd_trans hac hcd
  exact Nat.dvd_trans hab hbc
  -- <<< GAP g8

end DivisorFacts
