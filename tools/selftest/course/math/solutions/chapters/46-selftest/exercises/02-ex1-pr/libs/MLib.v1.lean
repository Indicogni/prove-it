-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Order.Basic
/-!
# MLib (variant 1)
Selftest course library built on Mathlib for check 19 in the math package.
Variant 1: `le_twice` is the lemma's name.
-/
namespace MLib

/-- Twice a natural number. -/
def twice (n : ℕ) : ℕ := n + n

theorem le_twice (n : ℕ) : n ≤ twice n := by
  unfold twice
  omega

end MLib
