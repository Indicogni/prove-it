-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BoundedForall
Two statements written with binder shorthand: `∀ n ≥ 5, …` and `∀ x ∈ [1, 2, 3], …`. What does
`intro` put into the context for the first one? The second one is closed by `decide`; why does
`decide` work here when it refuses a goal about an arbitrary `n`?
-/
namespace BoundedForall

/-- Every number that is at least 5 is at least 3. -/
theorem at_least_three : ∀ n ≥ 5, n ≥ 3 := by
  intro n hn -- @at b1 -- @safe
  exact Nat.le_trans (by decide) hn -- @at b2 -- @safe

/-- Every element of the list `[1, 2, 3]` is above 0. -/
theorem all_positive : ∀ x ∈ [1, 2, 3], x > 0 := by
  decide -- @at b3 -- @safe

end BoundedForall
