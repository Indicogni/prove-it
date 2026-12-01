-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FreshNames
One statement, proved twice, then a third proof in which the parameter is needed after the
`intro`. The parameter `n` comes with `hn : 0 < n`. The first proof introduces the bound number
under a fresh name, the second and third under the same name. Before each step, say which names
the state will show, and which number each hypothesis is about. Nothing here is new mathematics:
only the names change.
-/
namespace FreshNames

/-- `n` is positive, and every number is below its successor. The bound number gets a fresh name. -/
theorem succ_above_fresh (n : Nat) (hn : 0 < n) : 0 < n ∧ ∀ n : Nat, n < n + 1 := by
  constructor -- @at s1 -- @safe
  · exact hn -- @at s2 -- @safe
  · intro m -- @at s3 -- @safe
    exact Nat.lt_add_one m -- @at s4 -- @safe

/-- The same statement. This time `intro` reuses the name `n`. -/
theorem succ_above_same (n : Nat) (hn : 0 < n) : 0 < n ∧ ∀ n : Nat, n < n + 1 := by
  constructor -- @at t1 -- @safe
  · exact hn -- @at t2 -- @safe
  · intro n -- @at t3 -- @safe
    exact Nat.lt_add_one n -- @at t4 -- @safe

/-- The parameter `n` is needed after the `intro`, as an argument of `Nat.le_refl`, and `intro`
reuses its name. How does the proof reach the parameter? -/
theorem param_needed_same (n : Nat) (hn : 0 < n) : ∀ m : Nat, 0 < n ∧ n ≤ n ∧ m < m + 1 := by
  intro n -- @at u1 -- @safe
  exact ⟨hn, Nat.le_refl _, Nat.lt_add_one n⟩ -- @at u2 -- @safe

end FreshNames
