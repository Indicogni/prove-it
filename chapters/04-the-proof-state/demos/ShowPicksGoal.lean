-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ShowPicksGoal
Lesson 04-04. Two uses of `show` that change something. In `pick`, two goals are open and `show`
names the second one. In `restate`, the goal is `2 ∣ 1 + 1` and `show` writes it another way.
Compare the state before and after each `show` line.
-/
namespace ShowPicksGoal

theorem pick (p q : Prop) (hp : p) (hq : q) : p ∧ q := by
  constructor -- @at s1 -- @safe
  show q -- @at s2 -- @safe
  exact hq -- @at s3 -- @safe
  exact hp -- @at s4 -- @safe

theorem restate : 2 ∣ 1 + 1 := by
  show 2 ∣ 2 -- @at s5 -- @safe
  exact Nat.dvd_refl 2 -- @at s6 -- @safe

end ShowPicksGoal
