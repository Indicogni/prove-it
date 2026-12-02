-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RewriteIndex
Lesson 21-05. A connection pool carries its capacity in its type: `pool : Pool cap`. The goal
mentions `cap`, and `h` says that `cap` is 3. Rewriting `cap` with `h` looks harmless. Why does
Lean refuse it, and what in the goal still depends on `cap`?
-/
namespace RewriteIndex

/-- A pool of `cap` connections, `inUse` of them handed out. -/
structure Pool (cap : Nat) where
  inUse : Nat
  fits : inUse ≤ cap

/-- info: @Pool.inUse : {cap : Nat} → Pool cap → Nat -/
#guard_msgs in
#check @Pool.inUse

/--
info: fun cap pool => @LE.le Nat instLENat (@Pool.inUse cap pool) cap : (cap : Nat) → Pool cap → Prop
-/
#guard_msgs in
set_option pp.explicit true in
#check fun (cap : Nat) (pool : Pool cap) => pool.inUse ≤ cap

theorem inUse_le_cap (cap : Nat) (pool : Pool cap) (h : cap = 3) : pool.inUse ≤ cap := by
  rw [h]

end RewriteIndex
