-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# GrindHook
The chapter's hook, `∀ p q : Prop, p ∧ q → q ∧ p`, handed to `grind`, a tactic from Lean's
library (lesson 10-03 teaches it). Does a library tactic need anything from this chapter?
-/
namespace GrindHook

theorem and_swap : ∀ p q : Prop, p ∧ q → q ∧ p := by
  grind

end GrindHook
