-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Order.Basic
/-!
# MLib (variant 2)
Selftest course library built on Mathlib for check 19 in the math package.
Variant 2: the lemma is renamed `self_le_twice`, and `le_twice` is kept as a deprecated alias.
-/
namespace MLib

/-- Twice a natural number. -/
def twice (n : ℕ) : ℕ := n + n

theorem self_le_twice (n : ℕ) : n ≤ twice n := by
  unfold twice
  omega

@[deprecated self_le_twice (since := "2026-12-08")]
theorem le_twice (n : ℕ) : n ≤ twice n := self_le_twice n

end MLib
