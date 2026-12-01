-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PartialRfl
`collatzSteps` from `PartialOpaque.lean`, marked `partial`. From 1 the walk takes no steps, and
`#eval collatzSteps 1` agrees. The theorem below says so and closes it with `rfl`. What does
Lean answer?
-/
namespace PartialRfl

/-- One Collatz step: halve an even number, send an odd `n` to `3 * n + 1`. -/
def collatzNext (n : Nat) : Nat :=
  if n % 2 = 0 then n / 2 else 3 * n + 1

/-- The number of steps from `n` to 1. Accepted only because it is marked `partial`. -/
partial def collatzSteps (n : Nat) : Nat :=
  if n ≤ 1 then 0 else 1 + collatzSteps (collatzNext n)

theorem collatzSteps_one : collatzSteps 1 = 0 := rfl

end PartialRfl
