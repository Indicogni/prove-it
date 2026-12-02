-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
/-!
# ActiveEditors
Read-the-state item for lesson 32-02. `demos/TautoAfterExt.lean` tries this equation with `ext u`
and `tauto`, and `tauto` fails. Here you prove the same statement. It is about the share policy's
sets of users, not about how a service stores them.
-/
namespace ActiveEditors

/-- The users who are owners or editors, minus the suspended ones, are the owners who are not
suspended together with the editors who are not suspended. -/
theorem active_editors {User : Type*} (owners editors suspended : Set User) :
    (owners ∪ editors) \ suspended = (owners \ suspended) ∪ (editors \ suspended) := by
  -- >>> GAP g1 (read-state): prove the equation of sets.
  ext u
  simp only [Set.mem_sdiff, Set.mem_union]
  tauto
  -- <<< GAP g1

end ActiveEditors
