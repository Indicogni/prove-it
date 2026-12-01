-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NamespaceDot
A function named `Nat.triple`, written inside this file's namespace. Does `(4 : Nat).triple` find
it? Read the message: which name does Lean look for, and which name did the definition get?
-/
namespace NamespaceDot

/-- Three times `n`. -/
def Nat.triple (n : Nat) : Nat := 3 * n

/--
error: Invalid field `triple`: The environment does not contain `Nat.triple`, so it is not possible to project the field `triple` from an expression
  4
of type `Nat`
-/
#guard_msgs in
#eval (4 : Nat).triple

/-- info: 12 -/
#guard_msgs in
#eval NamespaceDot.Nat.triple 4

end NamespaceDot
