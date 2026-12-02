-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CannotMutate
Two reassignments Lean refuses. In `notMut` the variable was declared with `let`, not `let mut`.
In `sumWithForM` the reassignment sits inside a function passed to `List.forM`, outside the `do`
block that declared `s`. What does Lean say about each, and where does it point?
-/
namespace CannotMutate

/--
error: Variable `x` cannot be mutated. Only variables declared using `let mut` can be mutated.
      If you did not intend to mutate but define `x`, consider using `let x` instead
-/
#guard_msgs in
def notMut : Nat := Id.run do
  let x := 0
  x := 1
  return x

/--
error: Variable `s` cannot be mutated. Only variables declared using `let mut` can be mutated.
      If you did not intend to mutate but define `s`, consider using `let s` instead
-/
#guard_msgs in
def sumWithForM (xs : List Nat) : Nat := Id.run do
  let mut s := 0
  xs.forM (fun x => do s := s + x)
  return s

end CannotMutate
