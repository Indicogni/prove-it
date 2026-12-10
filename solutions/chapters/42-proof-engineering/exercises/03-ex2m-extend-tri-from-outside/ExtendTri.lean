-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import TriKit
/-!
# ExtendTri
Core item (math) for lesson 42-03. Two facts about triangular numbers, `tri n = 0 + 1 + ⋯ + n`,
proved from outside the library `TriKit`: its API has only `tri_zero` and `tri_succ`, and both
facts follow from one law the API lacks, which you state here. The grader runs this file against
two versions of the library, which compute `tri` in different ways.
-/
namespace ExtendTri

open TriKit

-- >>> GAP helpers (core): the law you add, stated and proved through the API.
/-- The numbers up to `m + n`: those up to `m`, those up to `n`, and `m * n` more. -/
theorem tri_add (m n : Nat) : tri (m + n) = tri m + tri n + m * n := by
  induction n with
  | zero => simp
  | succ k ih =>
    rw [← Nat.add_assoc, tri_succ, tri_succ, ih, Nat.mul_add, Nat.mul_one]
    omega
-- <<< GAP helpers

/-- The numbers up to `2n` add up to twice those up to `n`, plus `n` squared. -/
theorem tri_two_mul (n : Nat) : tri (2 * n) = 2 * tri n + n * n := by
  -- >>> GAP g1 (core): split `2 * n` into two halves.
  rw [Nat.two_mul, tri_add]
  omega
  -- <<< GAP g1

/-- Triangular numbers grow with `n`. -/
theorem tri_le_tri (m n : Nat) (h : m ≤ n) : tri m ≤ tri n := by
  -- >>> GAP g2 (core): write `n` as `m` plus what is left.
  have hn : n = m + (n - m) := by omega
  rw [hn, tri_add]
  omega
  -- <<< GAP g2

/-- `tri_le_tri` for `m = 2` and `n = 5`, which meet its hypothesis. -/
theorem tri_le_tri_witness : tri 2 ≤ tri 5 :=
  tri_le_tri 2 5 (by decide)

end ExtendTri
