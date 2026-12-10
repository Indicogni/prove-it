-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# KernelIgnoresIrreducible
Lesson 41-04, deeper fold. Read, do not write yet: `decide +kernel` hands the whole computation to
the kernel instead of the elaborator. `doubleI` is sealed with `@[irreducible]`, and plain `decide`
gets stuck on it (`IrreducibleDecide.lean`). Does the kernel respect the seal?
-/
namespace KernelIgnoresIrreducible

@[irreducible] def doubleI (n : Nat) : Nat := n + n

theorem doubleI_two : doubleI 2 = 4 := by
  decide +kernel

/-- info: 'KernelIgnoresIrreducible.doubleI_two' does not depend on any axioms -/
#guard_msgs in
#print axioms doubleI_two

end KernelIgnoresIrreducible
