-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NeedsIdRun
The hook's loop without `Id.run` in front of `do`. The result type is `Nat`, a plain number.
What does Lean need before it can read a `do` block, and what does it suggest?
-/
namespace NeedsIdRun

/--
error: invalid `do` notation, expected type is not a monad application
  Nat
You can use the `do` notation in pure code by writing `Id.run do` instead of `do`, where `Id` is
the identity monad.
-/
#guard_msgs (whitespace := lax) in
def sumNoRun (a : Array Nat) : Nat := do
  let mut s := 0
  for x in a do s := s + x
  return s

end NeedsIdRun
