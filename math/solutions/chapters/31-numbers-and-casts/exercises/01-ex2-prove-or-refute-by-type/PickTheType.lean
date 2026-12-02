-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Int.Notation
import Mathlib.Tactic.NormNum

/-!
# PickTheType
Core exercise for lesson 31-01. Three claims about every natural number, each with its negation:
two about the midpoint of a binary search, one about halving and doubling back. Exactly one
statement of each pair is true. Prove it, and leave the other one as shipped.
-/
namespace PickTheType

/-- The midpoint a binary search probes: `lo` plus half the gap. -/
def mid (lo hi : ℕ) : ℕ := lo + (hi - lo) / 2

/-- Claim: when `lo ≤ hi`, the probe never lands above `hi`. -/
theorem mid_le_hi : ∀ lo hi : ℕ, lo ≤ hi → mid lo hi ≤ hi := by
  -- >>> GAP g1 (core): prove the claim, or leave this slot as shipped and refute it below.
  intro lo hi h
  unfold mid
  omega
  -- <<< GAP g1

/-- The claim, negated. -/
theorem mid_le_hi_neg : ¬ ∀ lo hi : ℕ, lo ≤ hi → mid lo hi ≤ hi := by
  -- >>> GAP g2 (core): refute the claim, or leave this slot as shipped and prove it above.
  sorry -- GAP
  -- <<< GAP g2

/-- Claim: when `lo ≤ hi`, the probe always lands below `hi`. -/
theorem mid_lt_hi : ∀ lo hi : ℕ, lo ≤ hi → mid lo hi < hi := by
  -- >>> GAP g3 (core): prove the claim, or leave this slot as shipped and refute it below.
  sorry -- GAP
  -- <<< GAP g3

/-- The claim, negated. -/
theorem mid_lt_hi_neg : ¬ ∀ lo hi : ℕ, lo ≤ hi → mid lo hi < hi := by
  -- >>> GAP g4 (core): refute the claim, or leave this slot as shipped and prove it above.
  intro h
  exact absurd (h 3 3 (by decide)) (by decide)
  -- <<< GAP g4

/-- Claim: halving a natural number in ℕ and doubling the result in ℤ gives the number back. -/
theorem half_back : ∀ n : ℕ, ((n / 2 : ℕ) : ℤ) * 2 = n := by
  -- >>> GAP g5 (core): prove the claim, or leave this slot as shipped and refute it below.
  sorry -- GAP
  -- <<< GAP g5

/-- The claim, negated. -/
theorem half_back_neg : ¬ ∀ n : ℕ, ((n / 2 : ℕ) : ℤ) * 2 = n := by
  -- >>> GAP g6 (core): refute the claim, or leave this slot as shipped and prove it above.
  intro h
  exact absurd (h 7) (by decide)
  -- <<< GAP g6

end PickTheType
