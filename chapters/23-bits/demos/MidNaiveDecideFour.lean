-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MidNaiveDecideFour
Lesson 23-02: the same midpoint on 4-bit numbers, which have only 16 values each. The claim is
that the midpoint of `lo ≤ hi` lies between them. `decide` can check every pair. What does it
say, and does it name a pair?
-/
namespace MidNaiveDecideFour

/-- The naive midpoint at width 4. -/
def midNaive4 (lo hi : BitVec 4) : BitVec 4 := (lo + hi) / 2

theorem midNaive4_in_range :
    ∀ lo hi : BitVec 4, lo ≤ hi → lo ≤ midNaive4 lo hi ∧ midNaive4 lo hi ≤ hi := by
  decide

end MidNaiveDecideFour
