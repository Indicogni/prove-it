-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import TriSumLib
/-!
# BumpTheMathlibFile
Math-lens extra 42-04-ex4m. Two facts about triangular numbers as finite sums, from a file
written for an older release of a course library built on Mathlib. `./prove check` runs it against
version 2 of `TriSumLib`, which renamed a lemma and kept the old name as a deprecated alias, and
against version 3, which deleted the alias. The proofs must pass against both, with no
deprecation warning.
-/
namespace BumpTheMathlibFile

open Finset TriSumLib

/-- Twice the sum `0 + 1 + ⋯ + n` is `n * (n + 1)`. -/
theorem two_mul_sum_range (n : ℕ) : 2 * ∑ i ∈ range (n + 1), i = n * (n + 1) := by
  -- >>> GAP g1 (stretch): turn the sum into a triangular number, then use Gauss's formula.
  sorry -- GAP
  -- <<< GAP g1

/-- The sum `0 + 1 + ⋯ + n` is not always at most `2 * n`. -/
theorem not_sum_le_two_mul : ¬ ∀ n : ℕ, ∑ i ∈ range (n + 1), i ≤ 2 * n := by
  -- >>> GAP g2 (stretch): assume the bound for every `n`, then try it at one `n` where it fails.
  sorry -- GAP
  -- <<< GAP g2

end BumpTheMathlibFile
