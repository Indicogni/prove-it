-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum.Basic
/-!
# HockeyStick
Core exercise for lesson 34-05. Add the entries of column `k` of Pascal's triangle, from row 0 down
to row `n`: the total is the entry one row lower and one column to the right. The imports are
narrow on purpose: Mathlib's own version of this sum is not loaded, so the proof is yours. Which
rule of the triangle does the induction step need, and at which row and column?
-/
namespace HockeyStick

/-- The hockey-stick identity: column `k` of Pascal's triangle, from row 0 to row `n`, adds up to
`(n + 1).choose (k + 1)`. -/
theorem hockey_stick (n k : ℕ) :
    ∑ i ∈ Finset.range (n + 1), i.choose k = (n + 1).choose (k + 1) := by
  -- >>> GAP g1 (core): column k, from row 0 to row n, adds up to the entry below and to the right.
  induction n with
  | zero => rw [Finset.sum_range_one, Nat.choose_succ_succ', Nat.choose_zero_succ, add_zero]
  | succ m ih =>
    rw [Finset.sum_range_succ, ih, Nat.choose_succ_succ' (m + 1) k]
    ring
  -- <<< GAP g1

end HockeyStick
