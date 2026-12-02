-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# EuclidStuckAttempt
A teammate's file. They copied Euclid's algorithm with its measure, ran it on `30` and `12`, and
then tried to prove what `#eval` printed, first with `decide`, then with `rfl`. Which line does
Lean flag first, and where does the message say Lean got stuck?
-/
namespace EuclidStuckAttempt

/-- Euclid's algorithm, with the measure `b` and the proof that it shrinks at every call. -/
def euclid (a b : ℕ) : ℕ :=
  if b = 0 then a else euclid b (a % b)
termination_by b
decreasing_by exact Nat.mod_lt a (by omega)

#eval euclid 30 12 -- @at run

/-- First try: `decide` computes both sides. -/
theorem euclid_30_12 : euclid 30 12 = 6 := by
  decide -- @at d1

/-- Second try: both sides are the same number, so `rfl`. -/
theorem euclid_30_12' : euclid 30 12 = 6 := by
  rfl -- @at r1

end EuclidStuckAttempt
