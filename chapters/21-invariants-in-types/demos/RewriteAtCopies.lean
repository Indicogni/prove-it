-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RewriteAtCopies
Lesson 21-05 (M29). `rw [h] at pool` rewrites the type of the hypothesis `pool`. Does it change
`pool`, or make a new one? After the step, which pool does the goal talk about? The second proof
uses `subst h` instead: compare the two states.
-/
namespace RewriteAtCopies

/-- A pool of `cap` connections, `inUse` of them handed out. -/
structure Pool (cap : Nat) where
  inUse : Nat
  fits : inUse ≤ cap

theorem inUse_le_three (cap : Nat) (pool : Pool cap) (h : cap = 3) : pool.inUse ≤ 3 := by
  rw [h] at pool -- @at r1
  sorry

theorem inUse_le_three' (cap : Nat) (pool : Pool cap) (h : cap = 3) : pool.inUse ≤ 3 := by
  subst h -- @at u1
  exact pool.fits -- @at u2

end RewriteAtCopies
