-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PartialOpaque
The Collatz step count again, marked `partial`, so Lean accepts it without a termination proof.
It runs. What does Lean know about it inside a proof? `#print` shows what the definition became,
and `unfold` tries to read its body.
-/
namespace PartialOpaque

/-- One Collatz step: halve an even number, send an odd `n` to `3 * n + 1`. -/
def collatzNext (n : Nat) : Nat :=
  if n % 2 = 0 then n / 2 else 3 * n + 1

/-- The number of steps from `n` to 1. Accepted only because it is marked `partial`. -/
partial def collatzSteps (n : Nat) : Nat :=
  if n ≤ 1 then 0 else 1 + collatzSteps (collatzNext n)

/-- info: 111 -/
#guard_msgs in
#eval collatzSteps 27

/-- info: opaque PartialOpaque.collatzSteps : Nat → Nat -/
#guard_msgs in
#print collatzSteps

/--
error: Tactic `unfold` failed to unfold `collatzSteps` in
  collatzSteps 1 = 0
-/
#guard_msgs in
example : collatzSteps 1 = 0 := by unfold collatzSteps

/-- info: 'PartialOpaque.collatzSteps' does not depend on any axioms -/
#guard_msgs in
#print axioms collatzSteps

end PartialOpaque
