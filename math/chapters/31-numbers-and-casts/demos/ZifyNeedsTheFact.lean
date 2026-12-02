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
# ZifyNeedsTheFact
Lesson 31-02: `zify` on `hi - lo + lo = hi` over `ℕ`, without and with the fact `lo ≤ hi`; then
`zify [h]` alone on the cast of the range length. What is left each time?
-/
namespace ZifyNeedsTheFact

theorem gap_add (lo hi : ℕ) : hi - lo + lo = hi := by
  zify

theorem gap_add_of_le (lo hi : ℕ) (h : lo ≤ hi) : hi - lo + lo = hi := by
  zify [h]
  omega

theorem gap_cast_of_le (lo hi : ℕ) (h : lo ≤ hi) : ((hi - lo : ℕ) : ℤ) = (hi : ℤ) - lo := by
  zify [h]

end ZifyNeedsTheFact
