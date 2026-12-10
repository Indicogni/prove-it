-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# IrreducibleDecide
Lesson 41-04: `decide` proves `double 2 = 4` (see `Transparency.lean`). Here the definition is
marked `@[irreducible]`. What does `decide` report, and where does its evaluation stop?
-/
namespace IrreducibleDecide

@[irreducible] def doubleI (n : Nat) : Nat := n + n

example : doubleI 2 = 4 := by
  decide

end IrreducibleDecide
