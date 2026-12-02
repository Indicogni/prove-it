-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PoolBeside
Lesson 21-05, the invariant beside the type. The same database pool as in `PoolInside`, written
with plain numbers: the count of connections in use is a `Nat`, and "at most `cap` are in use" is
a theorem about each operation. Which theorem needs a hypothesis, and what happens to a caller who
cannot supply it? Nothing here models which connections are handed out, timeouts, or two requests
asking at once.
-/
namespace PoolBeside

/-- Hand out one more connection, if fewer than `cap` are in use: the new count, or `none` when
every connection is taken. -/
def acquire (cap inUse : Nat) : Option Nat :=
  if inUse < cap then some (inUse + 1) else none

/-- Take back one connection: the new count. -/
def release (inUse : Nat) : Nat := inUse - 1

/-- Whatever count `acquire` hands back fits in the pool. Does this need to know that the old
count fitted? -/
theorem acquire_fits (cap inUse next : Nat) (h : acquire cap inUse = some next) :
    next ≤ cap := by
  unfold acquire at h -- @at b1
  split at h -- @at b2
  · simp at h -- @at b3
    omega -- @at b4
  · contradiction -- @at b5

/-- Releasing keeps the count within the pool, for a caller who knows the old count fitted. -/
theorem release_fits (cap inUse : Nat) (h : inUse ≤ cap) : release inUse ≤ cap := by
  unfold release -- @at c1
  omega -- @at c2

/-- Without the hypothesis the claim is false: five in use in a pool of three. -/
theorem release_without_room : ¬ (release 5 ≤ 3) := by
  decide

#eval acquire 3 2 -- @at e1

#eval acquire 3 3 -- @at e2

#eval release 0 -- @at e3

#eval release 5 -- @at e4

end PoolBeside
