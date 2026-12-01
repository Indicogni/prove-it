-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SimpOnlyMissing
Lesson 10-01's error. `simp only` rewrites with exactly the lemmas listed and nothing else. Here
the list rewrites the length of a join but has no lemma for the length of the empty list, so a
piece of the goal stays. The sidecar expects the unsolved goal.
-/
namespace SimpOnlyMissing

/-- A log joined with another log and then with nothing. -/
theorem log_length (xs ys : List Nat) : (xs ++ ys ++ []).length = xs.length + ys.length := by
  simp only [List.length_append]

end SimpOnlyMissing
