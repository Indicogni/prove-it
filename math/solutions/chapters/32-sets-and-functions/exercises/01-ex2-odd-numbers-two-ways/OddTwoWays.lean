-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
import Mathlib.Algebra.Ring.Parity
/-!
# OddTwoWays
Core item for lesson 32-01. Two facts about the odd numbers as a set: the remainder description
and the `Odd` description give the same set, and one more than an even number is odd. Natural
numbers only; nothing here counts or lists the elements of a set.
-/
namespace OddTwoWays

-- >>> GAP helpers (core): lemmas of your own, if you want them.
-- <<< GAP helpers

/-- The numbers with remainder 1 on division by 2 are the odd numbers. -/
theorem odds_two_ways : {n : ℕ | n % 2 = 1} = {n | Odd n} := by
  -- >>> GAP g1 (core): two sets are equal when they have the same members.
  ext n
  rw [Set.mem_ofPred_eq, Set.mem_ofPred_eq, Nat.odd_iff]
  -- <<< GAP g1

/-- Every even number is one less than an odd number. -/
theorem evens_shift : {n : ℕ | Even n} ⊆ {n | Odd (n + 1)} := by
  -- >>> GAP g2 (core): take an even number apart, then build the odd witness.
  rintro n ⟨r, hr⟩
  exact ⟨r, by omega⟩
  -- <<< GAP g2

end OddTwoWays
