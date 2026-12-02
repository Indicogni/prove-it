-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
import Mathlib.Algebra.Ring.Parity
/-!
# EvensTwoWays
Lesson 32-01: two descriptions of the even numbers, one by remainder and one by `Even`. They are
built from different predicates. Are they the same set, and what does each step of the proof turn
the goal into? Nothing here lists or counts the even numbers.
-/
namespace EvensTwoWays

/-- The numbers with remainder 0 on division by 2, and the numbers that are `Even`: one set or two?
Before each step, say what the goal will become. -/
theorem evens_two_ways : {n : ℕ | n % 2 = 0} = {n | Even n} := by
  ext n -- @at s1 -- @safe
  rw [Set.mem_ofPred_eq, Set.mem_ofPred_eq] -- @at s2 -- @safe
  rw [Nat.even_iff] -- @at s3 -- @safe

end EvensTwoWays
