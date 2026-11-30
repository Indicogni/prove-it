-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Steps
Selftest source for Evaluation Stepper models: `double` by structural recursion, whose steps
reduce by `rfl`, and `halve` by well-founded recursion, which a Stepper model may not step.
-/
namespace Steps

/-- Double a number, one step per successor. -/
def double : Nat → Nat
  | 0 => 0
  | n + 1 => double n + 2

/-- Halve a number; `n - 2` is not a structural argument, so this is well-founded recursion. -/
def halve (n : Nat) : Nat :=
  if n < 2 then 0 else halve (n - 2) + 1
termination_by n
decreasing_by omega

end Steps
