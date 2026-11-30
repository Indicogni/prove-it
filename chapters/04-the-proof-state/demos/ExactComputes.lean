-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ExactComputes
Lesson 04-01. `exact e` compares the type of `e` with the goal. Here the goal is `2 ∣ 1 + 1` and
`Nat.dvd_refl 2` proves `2 ∣ 2`; in the second theorem the hypothesis proves `2 ∣ 1 + 1` and the
goal is `2 ∣ 2`. Does Lean accept either one?
-/
namespace ExactComputes

theorem two_dvd_sum : 2 ∣ 1 + 1 := by
  exact Nat.dvd_refl 2 -- @at e1 -- @safe

theorem two_dvd_two (h : 2 ∣ 1 + 1) : 2 ∣ 2 := by
  exact h -- @at e2 -- @safe

end ExactComputes
