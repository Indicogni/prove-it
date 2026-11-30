-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NewGoalsFirst
Lesson 04-02. The goal is `(p ∧ q) ∧ r`. The first `constructor` splits it into `p ∧ q` and `r`;
the second `constructor` splits only the first of those. Where do the two new goals go in the
list: in front of `r`, or behind it? No bullets here, so every line works on whatever goal is
first at that moment.
-/
namespace NewGoalsFirst

theorem nested (p q r : Prop) (hp : p) (hq : q) (hr : r) : (p ∧ q) ∧ r := by
  constructor -- @at n1
  constructor -- @at n2
  exact hp -- @at n3
  exact hq -- @at n4
  exact hr -- @at n5

end NewGoalsFirst
