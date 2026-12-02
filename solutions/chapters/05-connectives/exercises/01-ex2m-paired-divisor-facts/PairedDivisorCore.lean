-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PairedDivisorCore
Core 05-01-ex2m (math variant), on `Nat`. First the sum rule for divisors given as two arrows,
turned into the rule with one paired condition; then a bound on a common divisor whose three
conditions arrive packed into one conjunction. The library facts are `Nat.dvd_add` and
`Nat.le_of_dvd` (chapter 04). Nothing here is about `Int`.
-/
namespace PairedDivisorCore

/-- From the sum rule written as two arrows, the same rule with one paired condition. -/
theorem sum_paired (a b c : Nat) (add : a ∣ b → a ∣ c → a ∣ b + c) :
    a ∣ b ∧ a ∣ c → a ∣ b + c := by
  intro h
  -- >>> GAP g1 (core): prove a ∣ b + c from h and add.
  obtain ⟨hab, hac⟩ := h
  exact add hab hac
  -- <<< GAP g1

/-- `d ∣ a ∧ d ∣ b ∧ 0 < a + b` is read `d ∣ a ∧ (d ∣ b ∧ 0 < a + b)`. -/
theorem bound_of_triple (d a b : Nat) (h : d ∣ a ∧ d ∣ b ∧ 0 < a + b) : d ≤ a + b := by
  -- >>> GAP g2 (core): take the three facts out of h, then bound d.
  obtain ⟨hda, hdb, hpos⟩ := h
  exact Nat.le_of_dvd hpos (Nat.dvd_add hda hdb)
  -- <<< GAP g2

/-- Witness for `sum_paired`: the theorem itself at `a := 2`, `b := 4`, `c := 6`; `decide` proves
the hypothesis `add` at those values. -/
theorem sum_paired_witness : 2 ∣ 4 ∧ 2 ∣ 6 → 2 ∣ 4 + 6 :=
  sum_paired 2 4 6 (by decide)

/-- Witness for `bound_of_triple`: the theorem itself at `d := 3`, `a := 6`, `b := 9`. `decide`
proves the hypothesis `3 ∣ 6 ∧ 3 ∣ 9 ∧ 0 < 6 + 9` at those values. -/
theorem bound_of_triple_witness : 3 ≤ 6 + 9 :=
  bound_of_triple 3 6 9 (by decide)

end PairedDivisorCore
