-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LengthOnce
The length of a join of two lists set equal to the length of the join the other way round, and
one rewrite with `List.length_append`, whose left side is the length of a join. The goal holds
two such lengths.
Which of them does a single rewrite change, and what is the goal afterwards? The proof stops
there with `sorry`; this file proves nothing about lists.
-/
namespace LengthOnce

theorem length_once (xs ys : List Nat) : (xs ++ ys).length = (ys ++ xs).length := by
  rw [List.length_append] -- @at q1
  sorry

end LengthOnce
