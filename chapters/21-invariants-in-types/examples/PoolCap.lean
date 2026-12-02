-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PoolCap
Lesson 21-05, the Tactic Predictor. The edge service's database pool carries its capacity in its
type, `Pool cap`, and `h` says the capacity is 3. Which first move keeps the goal provable, and
what does each other move do to `pool`? Nothing here models real connections, timeouts or threads.
-/
namespace PoolCap

/-- The edge service's pool of database connections, with room for `cap` of them. `inUse` counts
the connections handed out, and `fits` is the proof that there are at most `cap`. It models the
count only: not which connections, not how long they are held. -/
structure Pool (cap : Nat) where
  inUse : Nat
  fits : inUse ≤ cap

/-- With a capacity of 3, at most 3 connections are in use. `pool.fits` says `≤ cap`; the goal
says `≤ 3`. Which first step connects them? -/
theorem inUse_le_three (cap : Nat) (pool : Pool cap) (h : cap = 3) : pool.inUse ≤ 3 := by
  subst h -- @at q1
  exact pool.fits -- @at q2

/-- The same goal. Can it be proved with no rewrite at all, leaving the type of `pool` as it is? -/
theorem inUse_le_three' (cap : Nat) (pool : Pool cap) (h : cap = 3) : pool.inUse ≤ 3 := by
  have hp := pool.fits -- @at k1
  omega -- @at k2

end PoolCap
