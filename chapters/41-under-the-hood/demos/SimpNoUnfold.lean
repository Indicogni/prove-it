-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SimpNoUnfold
Lesson 41-04: the goal `double n = 4` and the hypothesis `h : n + n = 4`. In `Transparency.lean`
another move closes a goal of this shape. What does `simp only [h]` answer here?
-/
namespace SimpNoUnfold

def double (n : Nat) : Nat := n + n

example (n : Nat) (h : n + n = 4) : double n = 4 := by
  simp only [h]

end SimpNoUnfold
