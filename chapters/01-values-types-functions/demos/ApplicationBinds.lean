-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ApplicationBinds
Lesson 01-03: `double 2 + 1` and `double (2 + 1)` differ only in parentheses. Does Lean apply
`double` before the addition, or after it?
-/
namespace ApplicationBinds

/-- `double n` is `n + n`. -/
def double (n : Nat) : Nat := n + n

/-- info: 5 -/
#guard_msgs in
#eval double 2 + 1

/-- info: 6 -/
#guard_msgs in
#eval double (2 + 1)

#eval double 2 + 1 -- @at noParens
#eval double (2 + 1) -- @at parens

end ApplicationBinds
