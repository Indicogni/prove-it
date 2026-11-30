-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BulletErrors
Lesson 04-02. The same two facts and the same goal as `FirstGoalOnly`, with each goal in its own
`·` block and the two `exact` lines in the wrong order. How many errors does Lean report now?
-/
namespace BulletErrors

theorem both (p q : Prop) (hp : p) (hq : q) : p ∧ q := by
  constructor
  · exact hq
  · exact hp

end BulletErrors
