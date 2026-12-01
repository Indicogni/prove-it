-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @version-scoped
/-!
# SearchFolded
Lesson 11-03's read-the-state item: `exact?` on a goal written with a course definition. The
claim is true. What did the search see, and what did it not see?
-/
namespace SearchFolded

/-- `isMultiple k n`: `n` is a multiple of `k`, that is, `k` divides `n`. A course definition
that gives divisibility a name in words. -/
def isMultiple (k n : Nat) : Prop :=
  k ∣ n

/-- error: `exact?` could not close the goal. Try `apply?` to see partial suggestions. -/
#guard_msgs in
example (k n : Nat) : isMultiple k (n * k) := by
  exact? -- @at f1

end SearchFolded
