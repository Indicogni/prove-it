-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# EuclidByEquation
Read-the-state item for lesson 33-02. `demos/EuclidStuckAttempt.lean` tries to prove this equation
with `decide`, then with `rfl`, and Lean refuses both. Here you prove the same equation. It is about
one input; it says nothing about `euclid` on other inputs.
-/
namespace EuclidByEquation

/-- Euclid's algorithm, with the measure `b` and the proof that it shrinks at every call. -/
def euclid (a b : ℕ) : ℕ :=
  if b = 0 then a else euclid b (a % b)
termination_by b
decreasing_by exact Nat.mod_lt a (by omega)

/-- Euclid's algorithm returns `6` on `30` and `12`. -/
theorem euclid_30_12 : euclid 30 12 = 6 := by
  -- >>> GAP g1 (read-state): prove it with a tactic that uses the equation of `euclid`.
  norm_num [euclid]
  -- <<< GAP g1

end EuclidByEquation
