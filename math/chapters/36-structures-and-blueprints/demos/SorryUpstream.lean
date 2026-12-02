-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.Group.Defs

/-!
# SorryUpstream
Lesson 36-05: a blueprint with two nodes. `step` is still `sorry`. `main` has no `sorry` of its
own: its proof is one line that uses `step`. Is `main` finished? Ask `#print axioms`.
-/
namespace SorryUpstream

theorem step {G : Type} [Group G] (a : G) : a * a⁻¹ = 1 := by
  sorry

theorem main {G : Type} [Group G] (a b : G) : a * b * b⁻¹ = a := by
  rw [mul_assoc, step, mul_one]

/-- info: 'SorryUpstream.main' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms main

end SorryUpstream
