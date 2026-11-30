-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FirstGoalOnly
Lesson 04-02: the chapter hook, as a file the lesson may quote. After `constructor` there are two
goals. Which one does `exact hq` work on?
-/
namespace FirstGoalOnly

theorem both (p q : Prop) (hp : p) (hq : q) : p ∧ q := by
  constructor -- @at f1
  exact hq -- @at f2

end FirstGoalOnly
