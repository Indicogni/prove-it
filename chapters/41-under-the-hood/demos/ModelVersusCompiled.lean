-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ModelVersusCompiled
Lesson 41-05 (misconception M79, final placement). `countBelow n` counts the numbers below `n`
that are divisible by 3. Someone attached a faster version with `@[implemented_by]`. The kernel
proves a fact about `countBelow 10`, and `#eval` prints `countBelow 10`. Do the two agree, and
which function does each one read?
-/
namespace ModelVersusCompiled

/-- The fast version: a closed formula, off by one. -/
def countBelowFast (n : Nat) : Nat := n / 3

/-- The model: walk down from `n`, counting multiples of 3. Compiled code runs `countBelowFast`
in its place. -/
@[implemented_by countBelowFast]
def countBelow : Nat → Nat
  | 0 => 0
  | k + 1 => countBelow k + (if k % 3 = 0 then 1 else 0)

/-- The kernel evaluates the model. -/
theorem countBelow_10 : countBelow 10 = 4 := by
  decide

/-- info: 3 -/
#guard_msgs in
#eval countBelow 10

/-- info: 'ModelVersusCompiled.countBelow_10' does not depend on any axioms -/
#guard_msgs in
#print axioms countBelow_10

end ModelVersusCompiled
