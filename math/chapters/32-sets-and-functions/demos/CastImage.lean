-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Basic.Real.Basic
/-!
# CastImage
Lessons 32-01 and 32-03: a set of natural numbers and a set of real numbers live in different
types. How do you get from one to the other, and does Lean ever do it without being asked?
-/
namespace CastImage

variable (s : Set ℕ)

/-- info: Nat.cast '' s : Set ℝ -/
#guard_msgs in
#check ((↑) : ℕ → ℝ) '' s

/--
error: Type mismatch
  s
has type
  Set ℕ
but is expected to have type
  Set ℝ
-/
#guard_msgs in
example : Set ℝ := s

end CastImage
