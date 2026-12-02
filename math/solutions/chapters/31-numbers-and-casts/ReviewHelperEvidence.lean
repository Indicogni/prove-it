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
# ReviewHelperEvidence
Maintainer evidence for REVIEW-ANSWER.md of 31-review. Not a learner file. The teammate's helper
`count_div_self` states `(count : ℚ) / count = 1` under the hypothesis `0 ≤ count`, which every
natural number satisfies; it is false at `count = 0`, where `0 / 0` takes the junk value 0, and the
repaired helper, guarded by `count ≠ 0`, holds.
-/
namespace ReviewHelperEvidence

/-- The average of `count` measurements whose sum is `total`. -/
def average (total count : ℕ) : ℚ := (total : ℚ) / count

/-- The shipped helper's statement is false: its negation holds, at `count = 0`. -/
theorem shipped_helper_false : ¬ ∀ count : ℕ, 0 ≤ count → (count : ℚ) / count = 1 := by
  intro h
  have h0 := h 0 (Nat.zero_le 0)
  norm_num at h0

/-- At the junk input the conclusion of `average_add_count` fails too: 0 is not 0 + 1. -/
theorem average_add_count_false_at_zero : average (10 + 0) 0 ≠ average 10 0 + 1 := by
  unfold average
  norm_num

/-- The repaired helper, with the guard. -/
theorem count_div_self (count : ℕ) (hc : count ≠ 0) : (count : ℚ) / count = 1 := by
  have hq : (count : ℚ) ≠ 0 := by exact_mod_cast hc
  exact div_self hq

end ReviewHelperEvidence
