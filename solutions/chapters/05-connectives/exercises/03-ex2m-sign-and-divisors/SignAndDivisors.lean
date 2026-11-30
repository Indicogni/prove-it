-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SignAndDivisors
Core item for lesson 05-03, math lens. A nonzero integer that is zero or positive is positive;
and if `a` divides `b` but not `c`, then `b` does not divide `c`. Core `Int` and `Nat` only;
the one library fact is `Nat.dvd_trans` (04-04).
-/
namespace SignAndDivisors

/-- The case split is made for you; close each case. -/
theorem pos_of_nonzero_case (x : Int) (h : x = 0 ∨ 0 < x) (hne : x ≠ 0) : 0 < x := by
  rcases h with hzero | hpos
  · -- the zero case
    -- >>> GAP g1 (core): this case contradicts hne.
    exact absurd hzero hne
    -- <<< GAP g1
  · -- the positive case
    -- >>> GAP g2 (core): the goal is already one of your hypotheses.
    exact hpos
    -- <<< GAP g2

/-- The goal is a negation, so the first move is made for you. -/
theorem not_dvd_of_dvd_of_not_dvd (a b c : Nat) (hab : a ∣ b) (hac : ¬ a ∣ c) : ¬ b ∣ c := by
  intro hbc
  -- >>> GAP g3 (core): prove False from hab, hbc and hac.
  exact hac (Nat.dvd_trans hab hbc)
  -- <<< GAP g3

/-- Witnesses: `pos_of_nonzero_case` at `x := 5`, and `not_dvd_of_dvd_of_not_dvd` at `a := 2`,
`b := 4`, `c := 9`; one `decide` per hypothesis, in order. -/
theorem pos_of_nonzero_case_witness : 0 < (5 : Int) :=
  pos_of_nonzero_case 5 (by decide) (by decide)

theorem not_dvd_of_dvd_of_not_dvd_witness : ¬ 4 ∣ 9 :=
  not_dvd_of_dvd_of_not_dvd 2 4 9 (by decide) (by decide)

end SignAndDivisors
