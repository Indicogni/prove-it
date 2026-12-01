-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Alternations
Gate 06: four claims about natural numbers, each with two quantifiers in a row. Every claim comes
with its negation, so each pair holds one true statement and one false one. For each pair, decide
which is true, prove it inside its GAP region, and leave the other region as shipped.
-/
namespace Alternations

/-- Claim 1: every natural number has a partner: a number that it divides and that divides it. -/
theorem partner_for_each : ∀ n : Nat, ∃ m : Nat, n ∣ m ∧ m ∣ n := by
  -- >>> GAP g1 (gate): prove claim 1, or leave it as shipped and refute it below.
  intro n
  exact Classical.byContradiction fun hne => hne ⟨n, Nat.dvd_refl n, Nat.dvd_refl n⟩
  -- <<< GAP g1

/-- The negation of claim 1. -/
theorem partner_for_each_neg : ¬ ∀ n : Nat, ∃ m : Nat, n ∣ m ∧ m ∣ n := by
  -- >>> GAP g2 (gate): refute claim 1, or leave it as shipped and prove claim 1 above.
  sorry -- GAP
  -- <<< GAP g2

/-- Claim 2: some natural number, added to any natural number, leaves it unchanged. -/
theorem adds_nothing : ∃ m : Nat, ∀ n : Nat, n + m = n := by
  -- >>> GAP g3 (gate): prove claim 2, or leave it as shipped and refute it below.
  exists 0
  intro n
  rfl
  -- <<< GAP g3

/-- The negation of claim 2. -/
theorem adds_nothing_neg : ¬ ∃ m : Nat, ∀ n : Nat, n + m = n := by
  -- >>> GAP g4 (gate): refute claim 2, or leave it as shipped and prove claim 2 above.
  sorry -- GAP
  -- <<< GAP g4

/-- Claim 3: below every natural number there is a number greater than 5. -/
theorem below_and_above_five : ∀ n : Nat, ∃ m : Nat, m < n ∧ 5 < m := by
  -- >>> GAP g5 (gate): prove claim 3, or leave it as shipped and refute it below.
  sorry -- GAP
  -- <<< GAP g5

/-- The negation of claim 3. -/
theorem below_and_above_five_neg : ¬ ∀ n : Nat, ∃ m : Nat, m < n ∧ 5 < m := by
  -- >>> GAP g6 (gate): refute claim 3, or leave it as shipped and prove claim 3 above.
  intro h
  obtain ⟨m, hm, _⟩ := h 0
  exact Nat.not_lt_zero m hm
  -- <<< GAP g6

/-- Claim 4: one natural number is a partner of every natural number: each divides it, and it divides each. -/
theorem one_partner_for_all : ∃ m : Nat, ∀ n : Nat, n ∣ m ∧ m ∣ n := by
  -- >>> GAP g7 (gate): prove claim 4, or leave it as shipped and refute it below.
  sorry -- GAP
  -- <<< GAP g7

/-- The negation of claim 4. -/
theorem one_partner_for_all_neg : ¬ ∃ m : Nat, ∀ n : Nat, n ∣ m ∧ m ∣ n := by
  -- >>> GAP g8 (gate): refute claim 4, or leave it as shipped and prove claim 4 above.
  rintro ⟨m, hm⟩
  obtain ⟨h0, _⟩ := hm 0
  obtain ⟨_, h1⟩ := hm 1
  exact absurd (Nat.dvd_trans h0 h1) (by decide)
  -- <<< GAP g8

end Alternations
