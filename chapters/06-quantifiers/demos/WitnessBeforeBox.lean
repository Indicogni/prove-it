-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WitnessBeforeBox
Some user is an owner, and every owner can edit, so some user can edit. This attempt picks the
user `guest` for the goal first and opens the "some owner" box afterwards. The proof stops at
`sorry`. Read the step list: after which step could no tactic finish the proof?
-/
namespace WitnessBeforeBox

theorem someone_can_edit (User : Type) (owner canEdit : User → Prop)
    (rule : ∀ u, owner u → canEdit u) (h : ∃ u, owner u) (guest : User) :
    ∃ u, canEdit u := by
  exists guest -- @at s1 -- @choice
  obtain ⟨u, hu⟩ := h -- @at s2 -- @safe
  sorry

end WitnessBeforeBox
