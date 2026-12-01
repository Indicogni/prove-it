-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HoleNamesItsType
Lesson 03-03. The pair has a hole, `_`, where its second proof should be. Lean cannot fill this
hole by itself. What does its message say the hole needs? The comment above the theorem is
Lean's message, locked in by `#guard_msgs`.
-/
namespace HoleNamesItsType

/--
error: don't know how to synthesize placeholder for argument `right`
context:
p q : Prop
hp : p
hq : q
⊢ q
-/
#guard_msgs in
theorem pair_hole (p q : Prop) (hp : p) (hq : q) : p ∧ q := ⟨hp, _⟩

end HoleNamesItsType
