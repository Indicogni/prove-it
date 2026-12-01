-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SomeOwner
The share policy of chapter 05, now over users. Owners can edit, and some user is an owner. Can
it be that no user can edit? The users and the rule are parameters; nothing here runs.
-/
namespace SomeOwner

/-- Owners can edit, and some user is an owner, so it is not the case that every user is locked
out. Which do you open first: the box `h`, or the assumption `hall`? -/
theorem some_owner_not_all_locked (User : Type) (owner canEdit : User → Prop)
    (ownerRule : ∀ u, owner u → canEdit u) (h : ∃ u, owner u) : ¬ ∀ u, ¬ canEdit u := by
  intro hall -- @at s1 -- @safe
  obtain ⟨u, hu⟩ := h -- @at s2 -- @safe
  exact hall u (ownerRule u hu) -- @at s3 -- @safe

end SomeOwner
