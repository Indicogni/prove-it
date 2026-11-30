-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisorForkCore
Core 05-02-ex2m (math variant). If `a` divides `b` or `a` divides `c`, and `b ∣ d`, `c ∣ e`,
then `a` divides `d` or `a` divides `e`. The case split is supplied; in each case one side of
the goal follows by `Nat.dvd_trans` and the other may be false, so each case is a choice. Core
`Nat` divisibility only.
-/
namespace DivisorForkCore

theorem dvd_or_dvd (a b c d e : Nat) (h : a ∣ b ∨ a ∣ c) (hbd : b ∣ d) (hce : c ∣ e) :
    a ∣ d ∨ a ∣ e := by
  rcases h with hab | hac
  · -- the case a ∣ b
    -- >>> GAP g1 (core): a divides b and b divides d: which side of the goal can you prove?
    left
    exact Nat.dvd_trans hab hbd
    -- <<< GAP g1
  · -- the case a ∣ c
    -- >>> GAP g2 (core): the other case, the other side.
    right
    exact Nat.dvd_trans hac hce
    -- <<< GAP g2

/-- Witness: `dvd_or_dvd` at `a := 2`, `b := 4`, `c := 9`, `d := 8`, `e := 27`; one `decide` per
hypothesis, in order. -/
theorem dvd_or_dvd_witness : 2 ∣ 8 ∨ 2 ∣ 27 :=
  dvd_or_dvd 2 4 9 8 27 (by decide) (by decide) (by decide)

end DivisorForkCore
