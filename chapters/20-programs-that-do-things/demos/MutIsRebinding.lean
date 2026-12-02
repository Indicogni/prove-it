-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MutIsRebinding
Two small programs with `let mut`. `snapshot` copies `x` into `before`, then reassigns `x`.
`captured` builds a function that reads `x`, then reassigns `x`, then calls the function. In a
language whose closures share the variable, `captured` would return 100. What does Lean return?
-/
namespace MutIsRebinding

def snapshot : Nat × Nat := Id.run do
  let mut x := 1
  let before := x
  x := x + 10
  return (before, x)

/-- info: (1, 11) -/
#guard_msgs in
#eval snapshot

def captured : Nat := Id.run do
  let mut x := 1
  let readX := fun (_ : Unit) => x
  x := 100
  return readX ()

/-- info: 1 -/
#guard_msgs in
#eval captured

end MutIsRebinding
