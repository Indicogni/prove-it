-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# IrreducibleExact
Lesson 41-04: the goal `doubleI n = 4` and the hypothesis `h : n + n = 4`. In `Transparency.lean`
another move closes a goal of this shape. What does `exact h` answer here?
-/
namespace IrreducibleExact

@[irreducible] def doubleI (n : Nat) : Nat := n + n

example (n : Nat) (h : n + n = 4) : doubleI n = 4 := by
  exact h

end IrreducibleExact
