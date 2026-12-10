-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WithReducibleRfl
Lesson 41-04: `rfl` closes `double n = n + n` (see `Transparency.lean`). `with_reducible` runs a
tactic allowed to unfold only reducible definitions. What happens to the same `rfl`?
-/
namespace WithReducibleRfl

def double (n : Nat) : Nat := n + n

example (n : Nat) : double n = n + n := by
  with_reducible rfl

end WithReducibleRfl
