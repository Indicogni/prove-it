---
id: 46-01-ex3
tier: stretch
minutes: 15
lesson: 46-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A second area

Lesson 46-01 entered linear algebra with four questions. Ask the same four in an area the course has not opened: derivatives of functions from ℝ to ℝ. The statement is locked:

```lean
theorem deriv_example (a : ℝ) : HasDerivAt (fun x : ℝ => x ^ 2 + 3 * x) (2 * a + 3) a := by
```

`HasDerivAt f f' a` is read "f has derivative f' at a". On paper the claim is the rule you know: the derivative of x² + 3x is 2x + 3.

Before you write any Lean, answer the four questions in your `NOTES.md`, under 46-01. In this area the second question, which definition or structure carries the idea, has a predicate for its answer, not a structure: the idea is carried by a statement about a function, and that is common in analysis. Use the documentation site's name search or `#check`; search tactics such as `exact?` are refused in graded files.

When you compare what you built with the goal, read both sides of Lean's message closely: Mathlib states its lemmas in a general shape, and the pieces may not match the goal as written until you clean them up. Two tactics that close a goal with a fact also differ in how far they unfold definitions: `exact` may unfold one such as `+` on functions to match the goal, while `simpa using` matches only up to reducible unfolding, so it does not see that `f + g` is `fun x => f x + g x`. `math/chapters/46-mathlib-in-depth/demos/DerivPowShape.lean` pins the messages of both and the routes that work.

The file is `math/chapters/46-mathlib-in-depth/exercises/01-ex3-a-second-area/DerivativeArea.lean`.

Done when: `./prove check 46-01-ex3` prints "goal met: pass".
