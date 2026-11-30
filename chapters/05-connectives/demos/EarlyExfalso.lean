-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EarlyExfalso
The step list for read-the-state item 05-03-st. The revoked owner: a user is an owner or an
editor, and their ownership was revoked, so they are an editor. `exfalso` at the start replaces
the goal `editor` by `False`. The owner case still closes (anchor `e3`), but in the editor case
the hypotheses are consistent and `False` cannot be proved (anchor `e4`).
-/
namespace EarlyExfalso

theorem editor_of_revoked (owner editor : Prop) (h : owner ∨ editor) (hRevoked : ¬owner) :
    editor := by
  exfalso -- @at e1 -- @choice
  rcases h with hOwner | hEditor -- @at e2 -- @safe
  · exact hRevoked hOwner -- @at e3 -- @safe
  · sorry -- @at e4

end EarlyExfalso
