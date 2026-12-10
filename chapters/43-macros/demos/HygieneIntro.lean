-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HygieneIntro
Lesson 43-03: a tactic macro `intro_h` that stands for `intro h`, and a proof that uses it and
then refers to `h` by name. The sidecar `HygieneIntro.check.toml` records what Lean reports.
-/
namespace HygieneIntro

/-- `intro_h` stands for `intro h`. -/
macro "intro_h" : tactic => `(tactic| intro h)

theorem keep (p : Prop) : p → p := by
  intro_h
  exact h

end HygieneIntro
