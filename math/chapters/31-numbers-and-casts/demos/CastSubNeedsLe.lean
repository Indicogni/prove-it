-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Int.Notation
import Mathlib.Tactic.NormNum

/-!
# CastSubNeedsLe
Lesson 31-02: `push_cast` on the cast of a difference of natural numbers, without and with the
fact `lo ≤ hi`, and the two values the subtraction can mean.
-/
namespace CastSubNeedsLe

theorem gap_cast (lo hi : ℕ) : ((hi - lo : ℕ) : ℤ) = (hi : ℤ) - lo := by
  push_cast

theorem gap_cast_of_le (lo hi : ℕ) (h : lo ≤ hi) : ((hi - lo : ℕ) : ℤ) = (hi : ℤ) - lo := by
  push_cast [h]
  rfl

/-- info: 0 -/
#guard_msgs in
#eval ((3 - 8 : ℕ) : ℤ)

/-- info: -5 -/
#guard_msgs in
#eval (3 : ℤ) - 8

end CastSubNeedsLe
