-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NestedByOrder
Lesson 04-05, for the deeper fold. Both halves of the pair are wrong: the first half is a tactic
block, the second a plain term. Lean reports both. In which order, and why? The messages are
pinned below with `#guard_msgs`.
-/
namespace NestedByOrder

/--
error: Application type mismatch: The argument
  hp
has type
  p
but is expected to have type
  q
in the application
  ⟨?m.3, hp⟩
---
error: Type mismatch
  hq
has type
  q
but is expected to have type
  p
-/
#guard_msgs in
theorem both (p q : Prop) (hp : p) (hq : q) : p ∧ q :=
  ⟨by exact hq, hp⟩

end NestedByOrder
