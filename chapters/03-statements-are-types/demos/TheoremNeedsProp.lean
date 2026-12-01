-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TheoremNeedsProp
Lesson 03-02. `theorem` and `def` both give a name to a value of a type. What happens when the
type of a `theorem` is `Nat`, and when the type of a `def` is a statement? Each comment above a
command is what Lean printed, locked in by `#guard_msgs`.
-/
namespace TheoremNeedsProp

/--
error: type of theorem `TheoremNeedsProp.two` is not a proposition
  Nat
-/
#guard_msgs in
theorem two : Nat := 2

/--
warning: Definition `two_eq_two` is a proposition; use `theorem` instead of `def`

Note: This linter can be disabled with `set_option linter.defProp false`
-/
#guard_msgs in
def two_eq_two : 2 = 2 := by
  rfl

end TheoremNeedsProp
