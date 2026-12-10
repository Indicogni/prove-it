-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# IrreducibleRfl
Lesson 41-04: `rfl` closes `double n = n + n` (see `Transparency.lean`). Here the definition is
sealed with `@[irreducible]`. What does `rfl` answer on the same equation?
-/
namespace IrreducibleRfl

@[irreducible] def doubleI (n : Nat) : Nat := n + n

example (n : Nat) : doubleI n = n + n := by
  rfl

end IrreducibleRfl
