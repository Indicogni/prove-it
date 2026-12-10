-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# PartialKernel
Lessons 41-04 (deeper fold) and 41-05, read only. A `partial def` reaches the kernel as an
`opaque` constant (lesson 09-04): a name and a type, no body. `decide +kernel` hands the
computation to the kernel, which unfolds any definition that has a body. Does it get past
`countDown`, or past a constant declared `opaque`?
-/
namespace PartialKernel

partial def countDown (n : Nat) : Nat := if n = 0 then 0 else countDown (n - 1)

/--
error: Tactic `decide` failed to reduce
  @decide (countDown 3 = 0) (instDecidableEqNat (countDown 3) 0)
to `true` or `false`.

Reduction got stuck at
  (countDown 3).beq 0
-/
#guard_msgs in
example : countDown 3 = 0 := by
  decide +kernel

/-- A constant declared `opaque` stops the kernel the same way. -/
opaque sealedThree : Nat := 3

/--
error: Tactic `decide` failed to reduce
  @decide (sealedThree = 3) (instDecidableEqNat sealedThree 3)
to `true` or `false`.

Reduction got stuck at
  sealedThree.beq 3
-/
#guard_msgs in
example : sealedThree = 3 := by
  decide +kernel

end PartialKernel
