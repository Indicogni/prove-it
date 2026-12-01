-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GcdIsAnAtom
Lesson 10-04. The gcd goal of `examples/ThreeFacts.lean`, given to each of the first two closers
of `first | decide | omega | simp` on its own. Both fail, for the reasons lesson 10-02 gave:
`decide` refuses a free variable, and `omega` treats `Nat.gcd a 0` (printed `a.gcd 0`) as an unknown number.
`#guard_msgs` pins both messages.
-/
namespace GcdIsAnAtom

/--
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  c ≥ 0
  b ≥ 0
  b - c ≥ 1
where
 b := ↑a
 c := ↑(a.gcd 0)
-/
#guard_msgs in
example (a : Nat) : Nat.gcd a 0 = a := by
  omega

/--
error: Expected type must not contain free variables
  a.gcd 0 = a

Hint: Use the `+revert` option to automatically clean up and revert free variables
-/
#guard_msgs in
example (a : Nat) : Nat.gcd a 0 = a := by
  decide

end GcdIsAnAtom
