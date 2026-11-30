-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisorFacts
Gate 04 twin: six proofs about divisibility on the natural numbers, with the same six shapes as
the primary gate. The library facts are `Nat.dvd_refl` (every number divides itself) and
`Nat.dvd_trans` (divisibility passes along a chain); the sum rule `Nat.dvd_add` appears only in a
teammate's stuck attempt. On `Nat`, `a ∣ b` means `b = a * k` for some natural number `k`
(`chapters/04-the-proof-state/demos/DvdMeaning.lean`): every number divides 0, and 0 divides only
0. The proofs use `∣` only through the two library facts.
-/
namespace DivisorFacts

theorem refl_and_links (a b c : Nat) (hab : a ∣ b) (hbc : b ∣ c) :
    a ∣ a ∧ a ∣ c ∧ b ∣ c := by
  constructor
  · exact Nat.dvd_refl a
  · -- the second goal: a ∣ c ∧ b ∣ c
    constructor
    · -- the first goal of this split
      -- >>> GAP g1 (core): close the first goal of this split.
      apply Nat.dvd_trans hab
      exact hbc
      -- <<< GAP g1
    · -- the second goal of this split
      -- >>> GAP g2 (core): close the second goal of this split.
      exact hbc
      -- <<< GAP g2

theorem dvd_backward (a b c d : Nat) (hcarry : a ∣ c → a ∣ d) :
    a ∣ b → b ∣ c → a ∣ d := by
  intro hab hbc
  -- >>> GAP g3 (core): work backward from a ∣ d with apply, one step at a time.
  apply hcarry
  apply Nat.dvd_trans hab
  assumption
  -- <<< GAP g3

theorem dvd_forward (a b c d e : Nat) (hab : a ∣ b) (hbc : b ∣ c) (hcd : c ∣ d) (hce : c ∣ e) :
    a ∣ d ∧ a ∣ e := by
  have hac : a ∣ c := Nat.dvd_trans hab hbc
  constructor
  · -- the first goal of the pair
    -- >>> GAP g4 (core): close this goal, using the named fact hac.
    exact Nat.dvd_trans hac hcd
    -- <<< GAP g4
  · -- the second goal of the pair
    -- >>> GAP g5 (core): close this goal, using hac again.
    exact Nat.dvd_trans hac hce
    -- <<< GAP g5

theorem dvd_term (a b c d : Nat) (hab : a ∣ b) (hbc : b ∣ c) (hcd : c ∣ d) :
    a ∣ d ∧ b ∣ d :=
  -- >>> GAP g6 (core): write a term after `:=`, with no `by`.
  ⟨Nat.dvd_trans hab (Nat.dvd_trans hbc hcd), Nat.dvd_trans hbc hcd⟩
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
