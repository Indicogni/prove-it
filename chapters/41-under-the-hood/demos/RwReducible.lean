-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RwReducible
Lesson 41-04: the goal `doubleR n = 4` and the hypothesis `h : n + n = 4`. In `Transparency.lean`
another move closes a goal of this shape. What does `rw [h]` answer here?
-/
namespace RwReducible

@[reducible] def doubleR (n : Nat) : Nat := n + n

example (n : Nat) (h : n + n = 4) : doubleR n = 4 := by
  rw [h]

end RwReducible
