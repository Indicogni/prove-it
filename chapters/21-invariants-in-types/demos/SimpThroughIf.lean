-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SimpThroughIf
Lesson 21-05. A connection pool carries its capacity in its type, and `h` says what the capacity
is. `simp [h]` is tried on two goals. In the first, after `Pool.acquire` is opened, `cap` sits in
the condition of an `if`. In the second, `cap` sits only in the type of `pool`. Where can `simp`
rewrite `cap`, and where can it not?
-/
namespace SimpThroughIf

/-- A pool of `cap` connections, `inUse` of them handed out. -/
structure Pool (cap : Nat) where
  inUse : Nat
  fits : inUse ≤ cap

/-- Hand out one more connection, if there is room. -/
def Pool.acquire {cap : Nat} (p : Pool cap) : Option (Pool cap) :=
  if h : p.inUse < cap then some ⟨p.inUse + 1, h⟩ else none

/-- A pool configured with no connections never hands one out. -/
theorem acquire_none_of_zero (cap : Nat) (h : cap = 0) (p : Pool cap) : p.acquire = none := by
  unfold Pool.acquire
  simp [h]

/-- error: `simp` made no progress -/
#guard_msgs in
theorem inUse_le_three (cap : Nat) (h : cap = 3) (pool : Pool cap) : pool.inUse ≤ 3 := by
  simp [h]

end SimpThroughIf
