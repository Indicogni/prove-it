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
      sorry -- GAP
      -- <<< GAP g1
    · -- the second goal of this split
      -- >>> GAP g2 (core): close the second goal of this split.
      sorry -- GAP
      -- <<< GAP g2

theorem dvd_backward (a b c d : Nat) (hcarry : a ∣ c → a ∣ d) :
    a ∣ b → b ∣ c → a ∣ d := by
  intro hab hbc
  -- >>> GAP g3 (core): work backward from a ∣ d with apply, one step at a time.
  sorry -- GAP
  -- <<< GAP g3

theorem dvd_forward (a b c d e : Nat) (hab : a ∣ b) (hbc : b ∣ c) (hcd : c ∣ d) (hce : c ∣ e) :
    a ∣ d ∧ a ∣ e := by
  have hac : a ∣ c := Nat.dvd_trans hab hbc
  constructor
  · -- the first goal of the pair
    -- >>> GAP g4 (core): close this goal, using the named fact hac.
    sorry -- GAP
    -- <<< GAP g4
  · -- the second goal of the pair
    -- >>> GAP g5 (core): close this goal, using hac again.
    sorry -- GAP
    -- <<< GAP g5

theorem dvd_term (a b c d : Nat) (hab : a ∣ b) (hbc : b ∣ c) (hcd : c ∣ d) :
    a ∣ d ∧ b ∣ d :=
  -- >>> GAP g6 (core): write a term after `:=`, with no `by`.
  sorry -- GAP
  -- <<< GAP g6

theorem dvd_sum_now (a b c d : Nat) (hab : a ∣ b) (hb : b ∣ c + d) : a ∣ c + d := by
  -- >>> GAP g7 (core): prove a ∣ c + d; the teammate's split by the sum rule is stuck.
  sorry -- GAP
  -- <<< GAP g7

theorem dvd_end_now (a b c d e : Nat) (hab : a ∣ b) (hbc : b ∣ c) (hcd : c ∣ d) (hed : e ∣ d) :
    a ∣ d := by
  -- >>> GAP g8 (core): prove a ∣ d; the teammate's route through e is stuck.
  sorry -- GAP
  -- <<< GAP g8

end DivisorFacts
