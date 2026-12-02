---
id: 35-05-ex1
tier: warm-up
minutes: 5
lesson: 35-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A line is continuous

The line `t ↦ 3 * t + 1` multiplies every distance by 3. Prove from the chapter's definition `ContAt` that it is continuous at every point `x`.

1. `line_contAt` (GAP `g1`): the statement is locked and the proof is blank. Make the moves of the worked proof `sq_contAt_one` (`examples/ContinuityByHand.lean`) in the same order: take the tolerance, answer with a window, prove the window is positive, take the point `y`.
2. Choose the window. Values move three times as far as points, so ask which `δ` turns "`y` is within `δ` of `x`" into "the values are within `ε`".
3. The goal mentions `(fun t => 3 * t + 1) y`. Use `change` to restate it as the distance between `3 * y + 1` and `3 * x + 1`, write that difference as a product, and split the absolute value with `abs_mul`.

In your own proof lines write `abs x` for the absolute value; Lean prints it back as `|x|`. The grader refuses `Continuous`, `ContinuousAt` and the best-known lemmas of Mathlib's continuity and limit library here: choosing the window is the exercise.

The file is `math/chapters/35-limits/exercises/05-ex1-a-line-is-continuous/LineContinuous.lean`.

Done when: `./prove check 35-05-ex1` prints "goal met: pass".
