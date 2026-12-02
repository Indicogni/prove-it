-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# TriangleContract
AI item 34-ai1. The team's contract for `triangle n`, the `n`-th triangle number
`1 + 2 + … + n`: the number of dots in a triangle with `n` rows. The assistant's definition is
copied into GAP `s1` unchanged, from `output/Triangle.lean.txt`. Below it, the contract's three
theorems test the definition on answers you know: is it the sum the team asked for?
-/
namespace TriangleContract

-- >>> GAP s1 (ai): the assistant's definition, as delivered. Judge it with the contract, then fix it. -- @shipped
def triangle (n : ℕ) : ℕ :=
  (Finset.range (n + 1)).sum (fun i => i)
-- <<< GAP s1

/-- Contract: a triangle with 3 rows has `1 + 2 + 3 = 6` dots. -/
theorem triangle_three : triangle 3 = 6 := by
  -- >>> GAP g1 (ai): check the value at 3.
  decide
  -- <<< GAP g1

/-- Contract: a triangle with no rows has no dots. -/
theorem triangle_zero : triangle 0 = 0 := by
  -- >>> GAP g2 (ai): check the value at 0.
  decide
  -- <<< GAP g2

/-- Contract: two copies of the triangle make an `n` by `n + 1` rectangle. -/
theorem two_mul_triangle (n : ℕ) : 2 * triangle n = n * (n + 1) := by
  -- >>> GAP g3 (ai): prove it for every n.
  unfold triangle
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [Finset.sum_range_succ, mul_add, ih]
    ring
  -- <<< GAP g3

end TriangleContract
