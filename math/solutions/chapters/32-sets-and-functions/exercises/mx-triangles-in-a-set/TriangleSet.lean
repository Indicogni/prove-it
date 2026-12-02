-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
/-!
# TriangleSet
Mixed item 32-mx. The triangle numbers 0, 1, 3, 6, 10, … count the dots in a triangle with `n` dots
on each side. Every one of them lies in the set of numbers `m` with `2 * m = n * (n + 1)`. Natural
numbers only.
-/
namespace TriangleSet

/-- The `n`-th triangle number: `0 + 1 + 2 + … + n`. -/
def triangle : ℕ → ℕ
  | 0 => 0
  | n + 1 => triangle n + (n + 1)

/-- The `n`-th triangle number is in the set of numbers whose double is `n * (n + 1)`. -/
theorem triangle_mem (n : ℕ) : triangle n ∈ {m | 2 * m = n * (n + 1)} := by
  -- >>> GAP g1 (mixed): prove it for every n.
  induction n with
  | zero => rfl
  | succ k ih =>
    change 2 * (triangle k + (k + 1)) = (k + 1) * (k + 1 + 1)
    have ih' : 2 * triangle k = k * (k + 1) := ih
    rw [Nat.mul_add, ih']
    ring
  -- <<< GAP g1

end TriangleSet
