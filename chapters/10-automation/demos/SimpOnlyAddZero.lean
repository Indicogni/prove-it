-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SimpOnlyAddZero
Lesson 10-01, after the read-the-error on `SimpOnlyMissing.lean`. Adding `List.length_nil` to the
list rewrites `[].length` to `0`, and the goal still does not close: `simp only` has no lemma for
`n + 0` either. The two fixes below do close it: one more lemma, or a different first lemma. The
sidecar expects the unsolved goal of the first theorem.
-/
namespace SimpOnlyAddZero

/-- A log joined with another log and then with nothing; the list now has two lemmas. -/
theorem log_length (xs ys : List Nat) : (xs ++ ys ++ []).length = xs.length + ys.length := by
  simp only [List.length_append, List.length_nil]

/-- Fix one: add the lemma for `n + 0` (lesson 07-02). -/
theorem log_length_add_zero (xs ys : List Nat) :
    (xs ++ ys ++ []).length = xs.length + ys.length := by
  simp only [List.length_append, List.length_nil, Nat.add_zero]

/-- Fix two: remove the empty list first, so no `[].length` ever appears. -/
theorem log_length_append_nil (xs ys : List Nat) :
    (xs ++ ys ++ []).length = xs.length + ys.length := by
  simp only [List.append_nil, List.length_append]

end SimpOnlyAddZero
