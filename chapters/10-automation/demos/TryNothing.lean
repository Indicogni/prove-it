-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TryNothing
Lesson 10-04. The chapter's hook claim, `x - 1 + 1 = x`, is false at `x = 0`, so no tactic can
close it. `try?` tries its list, finds nothing, and says so. `#guard_msgs` pins the message.
-/
namespace TryNothing

/--
error: Tactic `try?` failed: consider using `grind` manually, or `try? +missing` for partial proofs containing `sorry`

x : Nat
⊢ x - 1 + 1 = x
-/
#guard_msgs in
example (x : Nat) : x - 1 + 1 = x := by
  try?

end TryNothing
