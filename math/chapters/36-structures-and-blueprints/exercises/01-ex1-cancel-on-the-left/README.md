---
id: 36-01-ex1
tier: warm-up
minutes: 5
lesson: 36-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Cancel on the left

In every group, multiplying `b` on the left by `a` and then by `a⁻¹` gives `b` back: `a⁻¹ * (a * b) = b`. Prove it from the four laws of `MyGroup`, with no particular group in sight.

1. Read the goal as Lean groups it: `a⁻¹ * (a * b)`. Which of the four laws has a side that appears in it as written, and which side? (If it is the right side, rewrite with `←`, which reads the law from right to left.)
2. `inv_mul_cancel_left` (GAP `g1`): the statement is locked; write the whole proof. Cite each law with the class name in front, as `MyGroup.mul_assoc`. Mathlib's laws of the same names are about Mathlib's own classes and do not apply to `MyGroup`.

Known course bug: the grader does not yet accept `⁻¹` in the lines you write. This proof needs no `⁻¹` of your own: the ones it uses are already in the goal and in the laws you cite.

The file is `math/chapters/36-structures-and-blueprints/exercises/01-ex1-cancel-on-the-left/CancelOnTheLeft.lean`.

Done when: `./prove check 36-01-ex1` prints "goal met: pass".
