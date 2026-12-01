-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NotEveryoneEdits
Some user cannot edit, so "every user can edit" is false. This attempt uses the "every user"
hypothesis at `admin` first, and opens the "some user" box afterwards. The proof stops at
`sorry`. Read the step list: after which step could no tactic finish the proof?
-/
namespace NotEveryoneEdits

theorem not_everyone_edits (User : Type) (canEdit : User → Prop) (admin : User)
    (h : ∃ u, ¬ canEdit u) : ¬ ∀ u, canEdit u := by
  intro hall -- @at s1 -- @safe
  specialize hall admin -- @at s2 -- @choice
  obtain ⟨u, hu⟩ := h -- @at s3 -- @safe
  sorry

end NotEveryoneEdits
