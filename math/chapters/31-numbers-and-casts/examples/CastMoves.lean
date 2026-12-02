-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Zify
import Mathlib.Tactic.Qify
import Mathlib.Tactic.Lift
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.GCongr
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.NthRewrite

/-!
# CastMoves
Lesson 31-02's lab: four short proofs about a binary search's indices `lo ≤ hi`, each moving a
cast with one tactic. Before each cast tactic runs, where do you expect the arrows `↑` to be
after it: closer to the variables, gone, or where they were?
-/
namespace CastMoves

/-- The midpoint a binary search probes: `lo` plus half the gap. -/
def mid (lo hi : ℕ) : ℕ := lo + (hi - lo) / 2

/-- The range length, cast into `ℤ`, against the difference of the casts. -/
theorem range_len_int (lo hi : ℕ) (h : lo ≤ hi) : ((hi - lo : ℕ) : ℤ) = (hi : ℤ) - lo := by
  push_cast [h] -- @at s1
  rfl -- @at s2

/-- Split a range at a point `m` inside it: the two lengths, plus `lo`, give back `hi`. -/
theorem split_len (lo m hi : ℕ) (h1 : lo ≤ m) (h2 : m ≤ hi) : hi - m + (m - lo) + lo = hi := by
  zify [h1, h2] -- @at s3
  omega -- @at s4

/-- The midpoint, cast into `ℤ`, is at most `hi`. -/
theorem mid_le_hi_int (lo hi : ℕ) (h : lo ≤ hi) : (mid lo hi : ℤ) ≤ hi := by
  norm_cast -- @at s5
  unfold mid -- @at s6
  omega -- @at s7

/-- A comparison proved among integers, used among natural numbers. -/
theorem lo_le_hi_of_int (lo hi : ℕ) (h : (lo : ℤ) ≤ hi) : lo ≤ hi := by
  exact_mod_cast h -- @at s8

end CastMoves
