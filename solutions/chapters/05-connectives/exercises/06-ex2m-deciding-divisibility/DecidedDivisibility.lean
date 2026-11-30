-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DecidedDivisibility
Core exercise (math lens) for lesson 05-06, graded with `axioms = "constructive"`. Excluded
middle for `a ∣ b` holds without any classical axiom, because whether `a` divides `b` can be
computed and `by_cases` uses that computation. It leaves out every arithmetic fact.
-/
namespace DecidedDivisibility

theorem dvd_or_not_dvd (a b : Nat) : a ∣ b ∨ ¬ a ∣ b := by
  by_cases h : a ∣ b
  · -- a divides b
    -- >>> GAP g1 (core): h proves one side of the or; pick that side.
    left
    exact h
    -- <<< GAP g1
  · -- a does not divide b
    -- >>> GAP g2 (core): here h proves the other side.
    right
    exact h
    -- <<< GAP g2

/-- The goal is a negation, so the first move is supplied. -/
theorem not_dvd_of_not_both (a b c : Nat) (h : ¬(a ∣ b ∧ a ∣ c)) (hab : a ∣ b) : ¬ a ∣ c := by
  intro hac
  -- >>> GAP g3 (core): prove False from h, hab and hac.
  exact h ⟨hab, hac⟩
  -- <<< GAP g3

/-- Witness: `not_dvd_of_not_both` at `a := 2`, `b := 4`, `c := 9`; one `decide` per
hypothesis. -/
theorem not_dvd_of_not_both_witness : ¬ 2 ∣ 9 :=
  not_dvd_of_not_both 2 4 9 (by decide) (by decide)

end DecidedDivisibility
