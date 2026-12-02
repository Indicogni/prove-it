-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ConstructorOnOr
Lesson 05-02: `constructor` on a disjunction is a CHOICE. `Or` has two constructors, so
`constructor` takes the first one that fits, `Or.inl`, and Lean warns that `Or.inr` fits too.
The goal it leaves is the left side, which `hq` does not prove, so the next line fails.
`#guard_msgs` pins the warning and the error, so a toolchain change to either fails
`./prove dev facts --check`, and the file itself builds clean.
-/
namespace ConstructorOnOr

/--
warning: Tactic `constructor` applied constructor `Or.inl`, but `Or.inr` also matches the goal.

Hint: Use `constructor!` to apply the first matching constructor without this warning:
  [apply] constructor!
---
error: Type mismatch
  hq
has type
  q
but is expected to have type
  p
-/
#guard_msgs in
example (p q : Prop) (hq : q) : p ∨ q := by
  constructor
  exact hq

end ConstructorOnOr
