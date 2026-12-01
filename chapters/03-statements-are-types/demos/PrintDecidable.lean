-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @version-scoped
/-!
# PrintDecidable
Lesson 03-01, for a fold. What is a decision procedure, as Lean defines it on this toolchain?
`#print` shows the definition of `Decidable`. Its shape has changed between Lean releases, so
the course reads it from the pinned toolchain.
-/
namespace PrintDecidable

/--
info: class Decidable (p : Prop) : Type
number of parameters: 1
fields:
  Decidable.decide : Bool
  Decidable.reflects_decide : (decide p).Reflects p
constructor:
  Decidable.intro {p : Prop} (decide : Bool) (reflects_decide : decide.Reflects p) : Decidable p
-/
#guard_msgs in
#print Decidable

end PrintDecidable
