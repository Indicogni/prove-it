-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
import Mathlib
/-!
# GrindPreview
Lesson 31-03 (`:::preview` only): Lean's `grind` on three goals of the lesson. Which territories of
the map does one tactic cover, and which goal is outside all of them? Read-only: `grind` is
taught in lesson 10-03, which the Mathematics express path does not include.
-/
namespace GrindPreview

-- The square of a sum, an equation in every commutative ring.
example (a b : ℝ) : (a + b) ^ 2 = a ^ 2 + 2 * a * b + b ^ 2 := by
  grind

-- The mean of two numbers is at least the smaller one, from a hypothesis.
example (lo hi : ℝ) (h : lo ≤ hi) : lo ≤ (lo + hi) / 2 := by
  grind

-- The two-square inequality.
/-- error: `grind` failed -/
#guard_msgs (substring := true) in
example (a b : ℝ) : 2 * a * b ≤ a ^ 2 + b ^ 2 := by
  grind

end GrindPreview
