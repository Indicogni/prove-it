-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GrindOnlyLengths
Lesson 10-04. The lengths goal of the lab, closed by `grind only` with the one lemma the proof
needs, and by the two-line proof that the lesson keeps. What does each line of the second proof
tell a reader that the first does not?
-/
namespace GrindOnlyLengths

/-- `grind only` with the lemma about the length of an append. -/
theorem by_grind_only (xs ys : List Nat) : (xs ++ ys).length = ys.length + xs.length := by
  grind only [List.length_append]

/-- The rewrite, then the arithmetic, one line each. -/
theorem by_simp_only (xs ys : List Nat) : (xs ++ ys).length = ys.length + xs.length := by
  simp only [List.length_append] -- @at l1
  omega -- @at l2

end GrindOnlyLengths
