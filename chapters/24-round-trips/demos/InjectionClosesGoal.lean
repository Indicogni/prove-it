-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# InjectionClosesGoal
Lesson 24-03: the goal is the tail equation `xs = ys`, and `h` equates two list cells. After
`injection h with hxy hxs`, the plan is to finish with `exact hxs`. What does Lean say?
-/
namespace InjectionClosesGoal

theorem tail_of_cons (x y : UInt8) (xs ys : List UInt8) (h : x :: xs = y :: ys) : xs = ys := by
  injection h with hxy hxs
  exact hxs

end InjectionClosesGoal
