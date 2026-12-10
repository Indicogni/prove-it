-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HygieneState
Lesson 43-03: the same macro `intro_h`, followed by a step that does not name the hypothesis.
Put the cursor after `intro_h` and read the name of the new hypothesis in the goal. Then
`intro_h` used three times in a row: how does Lean tell the three hypotheses apart?
-/
namespace HygieneState

/-- `intro_h` stands for `intro h`. -/
macro "intro_h" : tactic => `(tactic| intro h)

theorem keep (p : Prop) : p → p := by
  intro_h -- @at h1
  assumption -- @at h2

theorem first_of_three (a b c : Prop) : a → b → c → a := by
  intro_h
  intro_h
  intro_h -- @at h3
  assumption

end HygieneState
