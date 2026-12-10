-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import TriLib
/-!
# MigrateTheTriangle
Core 42-04-ex2m. Two divisibility facts about triangular numbers. `./prove check` runs this file
against version 2 of `TriLib`, which renamed `tri_succ` to `tri_add_one` and kept the old name as a
deprecated alias, and against version 3, which deleted the alias and untagged `tri_zero`. The
proofs must pass against both.
-/
namespace MigrateTheTriangle

open TriLib

-- >>> GAP helpers (core): state and prove closed forms for `tri (2 * k)` and `tri (2 * k + 1)`.
-- <<< GAP helpers

/-- `k` divides the `2k`-th triangular number. -/
theorem dvd_tri_two_mul (k : Nat) : k ∣ tri (2 * k) := by
  -- >>> GAP g1 (core): rewrite with your closed form, then name the divisor.
  sorry -- GAP
  -- <<< GAP g1

/-- `k + 1` divides the `(2k + 1)`-th triangular number. -/
theorem succ_dvd_tri_two_mul_add_one (k : Nat) : k + 1 ∣ tri (2 * k + 1) := by
  -- >>> GAP g2 (core): rewrite with your closed form, then name the divisor.
  sorry -- GAP
  -- <<< GAP g2

end MigrateTheTriangle
