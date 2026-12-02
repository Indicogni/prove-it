---
id: 36-01-ex3
tier: stretch
minutes: 12
lesson: 36-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The right inverse

`MyGroup` asks only for `a⁻¹ * a = 1`: the inverse undoes `a` from the left. Prove that it also undoes `a` from the right, and then the rule for the inverse of a product. The file supplies the cancellation law `mul_left_cancel`, proved, as in the lesson's worked file.

1. `mul_inv_cancel` (GAP `g1`): `a * a⁻¹ = 1`. The inverse law has the wrong shape for this goal. Instead, put a well-chosen element on the left of both sides with `apply mul_left_cancel (a := …)`, then simplify each side with the laws.
2. `mul_inv_rev` (GAP `g2`): `(a * b)⁻¹ = b⁻¹ * a⁻¹`. The same move works, with a different element in front, and now `mul_inv_cancel` is one of your tools.

Both statements are locked.

The file is `math/chapters/36-structures-and-blueprints/exercises/01-ex3-the-right-inverse/TheRightInverse.lean`.

Known course bug: the grader does not yet accept `⁻¹` in the lines you write. Until it is fixed, `./prove check 36-01-ex3` cannot print the line below: treat the exercise as done when the only failures it prints are `policy:` lines about `⁻¹`.

Done when: `./prove check 36-01-ex3` prints "goal met: pass".
