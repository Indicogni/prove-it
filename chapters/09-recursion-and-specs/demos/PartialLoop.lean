-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PartialLoop
Why does `partial` hide the body? `spin n` calls itself and adds one, forever. If Lean let a proof
read the line `spin n = spin n + 1`, what could you prove from it? The same function without
`partial` is refused, and a `partial` function whose result type has no values is refused too.
-/
namespace PartialLoop

/-- A function that never returns. Accepted, because it is `partial`. -/
partial def spin (n : Nat) : Nat := spin n + 1

/-- info: opaque PartialLoop.spin : Nat → Nat -/
#guard_msgs in
#print spin

/--
error: fail to show termination for
  PartialLoop.spinPlain
with errors
failed to infer structural recursion:
Not considering parameter n of PartialLoop.spinPlain:
  it is unchanged in the recursive calls
no parameters suitable for structural recursion

well-founded recursion cannot be used, `PartialLoop.spinPlain` does not take any (non-fixed) arguments
-/
#guard_msgs in
def spinPlain (n : Nat) : Nat := spinPlain n + 1

/--
error: failed to compile 'partial' definition `PartialLoop.stuck`, could not prove that the type
  Nat → Empty
is nonempty.

This process uses multiple strategies:
- It looks for a parameter that matches the return type.
- It tries synthesizing 'Inhabited' and 'Nonempty' instances for the return type, while making every parameter into a local 'Inhabited' instance.
- It tries unfolding the return type.

If the return type is defined using the 'structure' or 'inductive' command, you can try adding a 'deriving Nonempty' clause to it.
-/
#guard_msgs in
partial def stuck (n : Nat) : Empty := stuck n

end PartialLoop
