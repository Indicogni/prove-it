-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NatClaims
Gate 06 twin: four claims about natural numbers, each with two quantifiers in a row. Every claim
comes with its negation, so each pair holds one true statement and one false one. For each pair,
decide which is true, prove it inside its GAP region, and leave the other region as shipped.
-/
namespace NatClaims

/-- Claim 1: every natural number divides some number below it. -/
theorem divides_below : ∀ n : Nat, ∃ m : Nat, n ∣ m ∧ m < n := by
  -- >>> GAP g1 (gate): prove claim 1, or leave it as shipped and refute it below.
  sorry -- GAP
  -- <<< GAP g1

/-- The negation of claim 1. -/
theorem divides_below_neg : ¬ ∀ n : Nat, ∃ m : Nat, n ∣ m ∧ m < n := by
  -- >>> GAP g2 (gate): refute claim 1, or leave it as shipped and prove claim 1 above.
  intro h
  obtain ⟨m, _, hm⟩ := h 0
  exact Nat.not_lt_zero m hm
  -- <<< GAP g2

/-- Claim 2: every natural number has a level: a number at most it and at least it. -/
theorem level_for_each : ∀ n : Nat, ∃ m : Nat, m ≤ n ∧ n ≤ m := by
  -- >>> GAP g3 (gate): prove claim 2, or leave it as shipped and refute it below.
  intro n
  exact Classical.byContradiction fun hne => hne ⟨n, Nat.le_refl n, Nat.le_refl n⟩
  -- <<< GAP g3

/-- The negation of claim 2. -/
theorem level_for_each_neg : ¬ ∀ n : Nat, ∃ m : Nat, m ≤ n ∧ n ≤ m := by
  -- >>> GAP g4 (gate): refute claim 2, or leave it as shipped and prove claim 2 above.
  sorry -- GAP
  -- <<< GAP g4

/-- Claim 3: some natural number, subtracted from any natural number, leaves it unchanged. -/
theorem subtracts_nothing : ∃ m : Nat, ∀ n : Nat, n - m = n := by
  -- >>> GAP g5 (gate): prove claim 3, or leave it as shipped and refute it below.
  exists 0
  intro n
  rfl
  -- <<< GAP g5

/-- The negation of claim 3. -/
theorem subtracts_nothing_neg : ¬ ∃ m : Nat, ∀ n : Nat, n - m = n := by
  -- >>> GAP g6 (gate): refute claim 3, or leave it as shipped and prove claim 3 above.
  sorry -- GAP
  -- <<< GAP g6

/-- Claim 4: one natural number is a level of every natural number: at most each, and at least each. -/
theorem one_level_for_all : ∃ m : Nat, ∀ n : Nat, m ≤ n ∧ n ≤ m := by
  -- >>> GAP g7 (gate): prove claim 4, or leave it as shipped and refute it below.
  sorry -- GAP
  -- <<< GAP g7

/-- The negation of claim 4. -/
theorem one_level_for_all_neg : ¬ ∃ m : Nat, ∀ n : Nat, m ≤ n ∧ n ≤ m := by
  -- >>> GAP g8 (gate): refute claim 4, or leave it as shipped and prove claim 4 above.
  rintro ⟨m, hm⟩
  obtain ⟨hm0, _⟩ := hm 0
  obtain ⟨_, h1m⟩ := hm 1
  exact absurd (Nat.le_trans h1m hm0) (by decide)
  -- <<< GAP g8

end NatClaims
