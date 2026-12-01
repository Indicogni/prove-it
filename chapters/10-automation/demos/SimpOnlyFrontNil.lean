-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SimpOnlyFrontNil
Read-the-state item 10-01-st. The same goal as `SimpOnlyFront.lean`, with the length lemma for the
empty list added to the list. Is the goal closed now? If not, what is left?
-/
namespace SimpOnlyFrontNil

/-- Nothing, then a log, then another log. -/
theorem front_length (xs ys : List Nat) : ([] ++ xs ++ ys).length = xs.length + ys.length := by
  simp only [List.length_append, List.length_nil]

end SimpOnlyFrontNil
