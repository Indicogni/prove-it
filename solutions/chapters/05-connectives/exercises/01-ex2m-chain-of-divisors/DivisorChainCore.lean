-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisorChainCore
Core 05-01-ex2m (math variant). Transitivity of divisibility on `Nat`: first the step rule given as
two arrows, turned into the rule with one paired condition; then a chain of four numbers packed
into one conjunction. The only library fact needed is
`Nat.dvd_trans` (lesson 04-04). Nothing here is about `Int`.
-/
namespace DivisorChainCore

/-- From the step rule written as two arrows, the same rule with one paired condition. -/
theorem dvd_chain_paired (a b c : Nat) (step : a ∣ b → b ∣ c → a ∣ c) :
    a ∣ b ∧ b ∣ c → a ∣ c := by
  intro h
  -- >>> GAP g1 (core): prove a ∣ c from h and step.
  obtain ⟨hab, hbc⟩ := h
  exact step hab hbc
  -- <<< GAP g1

/-- `a ∣ b ∧ b ∣ c ∧ c ∣ d` is read `a ∣ b ∧ (b ∣ c ∧ c ∣ d)`. -/
-- >>> GAP g2 (core): take the three facts out of h, then chain them twice.
theorem dvd_chain_four (a b c d : Nat) (h : a ∣ b ∧ b ∣ c ∧ c ∣ d) : a ∣ d := by
  obtain ⟨hab, hbc, hcd⟩ := h
  exact Nat.dvd_trans (Nat.dvd_trans hab hbc) hcd
-- <<< GAP g2

/-- Witness for `dvd_chain_paired`: the theorem itself at `a := 2`, `b := 4`, `c := 8`; `decide`
proves the hypothesis `step` at those values. -/
theorem dvd_chain_paired_witness : 2 ∣ 4 ∧ 4 ∣ 8 → 2 ∣ 8 :=
  dvd_chain_paired 2 4 8 (by decide)

/-- Witness for `dvd_chain_four`: the theorem itself at `a := 2`, `b := 4`, `c := 8`, `d := 16`.
`decide` proves the hypothesis `2 ∣ 4 ∧ 4 ∣ 8 ∧ 8 ∣ 16` at those values. -/
theorem dvd_chain_four_witness : 2 ∣ 16 :=
  dvd_chain_four 2 4 8 16 (by decide)

end DivisorChainCore
