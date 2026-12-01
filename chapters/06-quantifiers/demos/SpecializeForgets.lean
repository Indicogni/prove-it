-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SpecializeForgets
Every user can edit, so `alice` and `bob` can both edit. This attempt starts with
`specialize`, then splits the goal. The second case stops at `sorry`. Read the step list: after
which step could no tactic finish the proof?
-/
namespace SpecializeForgets

theorem both_can_edit (User : Type) (canEdit : User → Prop) (h : ∀ u, canEdit u)
    (alice bob : User) : canEdit alice ∧ canEdit bob := by
  specialize h alice -- @at s1 -- @choice
  constructor -- @at s2 -- @safe
  · exact h -- @at s3 -- @safe
  · sorry

/-- The same start with `have` instead: compare the context after this step with the one after
`specialize`. -/
theorem both_can_edit_have (User : Type) (canEdit : User → Prop) (h : ∀ u, canEdit u)
    (alice bob : User) : canEdit alice ∧ canEdit bob := by
  have ha := h alice -- @at k1 -- @safe
  sorry

end SpecializeForgets
