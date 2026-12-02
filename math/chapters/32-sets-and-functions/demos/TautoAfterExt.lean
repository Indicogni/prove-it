-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
/-!
# TautoAfterExt
Lesson 32-02, read the error. A teammate states that the users who may edit and are not suspended
are the owners who are not suspended together with the editors who are not suspended. They open
the equation with `ext u` and hand the rest to `tauto`. What does `tauto` see?
-/
namespace TautoAfterExt

theorem active_editors {User : Type*} (owners editors suspended : Set User) :
    (owners ∪ editors) \ suspended = (owners \ suspended) ∪ (editors \ suspended) := by
  ext u
  tauto

end TautoAfterExt
