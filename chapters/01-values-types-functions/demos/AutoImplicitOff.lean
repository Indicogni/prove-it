-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AutoImplicitOff
Lesson 01-04: the same slip, `a` where `α` was meant, with the course's setting: `autoImplicit` is
off, so every type variable is written in braces. What does Lean say now?
-/
namespace AutoImplicitOff

/--
error: Unknown identifier `a`

Note: It is not possible to treat `a` as an implicitly bound variable here because the `autoImplicit` option is set to `false`.
-/
#guard_msgs in
def firstOf {α : Type} (x : α) (_ : a) : α := x

end AutoImplicitOff
