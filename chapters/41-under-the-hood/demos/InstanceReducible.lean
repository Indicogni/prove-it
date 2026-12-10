-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# InstanceReducible
Lesson 41-04, deeper fold. Read, do not write: `with_reducible_and_instances` is not one of the
course's tactics. `a + 0` reaches `Nat.add` only through two instances, `instHAdd` and
`instAddNat`. Which setting lets `rfl` see through them: reducible only, or reducible and
instances?
-/
namespace InstanceReducible

/--
error: Tactic `rfl` failed: The left-hand side
  a + 0
is not definitionally equal to the right-hand side
  a

a : Nat
⊢ a + 0 = a
-/
#guard_msgs in
example (a : Nat) : a + 0 = a := by
  with_reducible rfl

#guard_msgs in
example (a : Nat) : a + 0 = a := by
  with_reducible_and_instances rfl

end InstanceReducible
