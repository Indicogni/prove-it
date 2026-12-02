-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Algebra.Group.Nat.Even
/-!
# EvensNotRfl
Lesson 32-01: the even numbers described by remainder and described by `Even`. The two sets have
the same members. Does `rfl` prove them equal, and if not, what does Lean compare?
-/
namespace EvensNotRfl

/--
error: Tactic `rfl` failed: The left-hand side
  {n | n % 2 = 0}
is not definitionally equal to the right-hand side
  {n | Even n}

⊢ {n | n % 2 = 0} = {n | Even n}
-/
#guard_msgs in
example : {n : ℕ | n % 2 = 0} = {n | Even n} := by
  rfl

end EvensNotRfl
