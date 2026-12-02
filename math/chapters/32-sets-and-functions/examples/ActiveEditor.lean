-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
/-!
# ActiveEditor
Lesson 32-02, code lens: the share policy as sets of users. An editor who is not suspended may
edit: is such a user among the owners and editors, minus the suspended users? What does the
hypothesis about `suspendedᶜ` say once it is taken apart? The sets are given; the file says
nothing about how a real service stores or checks them.
-/
namespace ActiveEditor

/-- An editor who is not suspended is an owner or an editor, and not suspended. -/
theorem active_editor_can_edit {User : Type*} (owners editors suspended : Set User) :
    editors ∩ suspendedᶜ ⊆ (owners ∪ editors) \ suspended := by
  rintro u ⟨he, hns⟩ -- @at a1 -- @safe
  exact ⟨Or.inr he, hns⟩ -- @at a2

end ActiveEditor
