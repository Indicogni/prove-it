-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
import Lean
/-!
# InitializeAttr
Lesson 45-03, deeper fold. Read-only: attributes are not taught in this course. The `initialize`
line below registers a tag attribute `@[reviewed]`, with a validation that refuses anything that
is not a theorem. An `initialize` line runs when another file imports this one, not while this
file is read. Can this file use `@[reviewed]` on a theorem of its own?
-/
namespace InitializeAttr
open Lean

/-- The tag `@[reviewed]`: a person has read this theorem. Refused on anything else. -/
initialize reviewedAttr : TagAttribute ←
  registerTagAttribute `reviewed "a person has read this theorem"
    (validate := fun n => do
      unless (← getConstInfo n).isTheorem do
        throwError "@[reviewed] goes on theorems only; {n} is not one")

/-- error: Unknown attribute `[reviewed]` -/
#guard_msgs in
@[reviewed] theorem two_add_two : 2 + 2 = 4 := by
  decide

end InitializeAttr
