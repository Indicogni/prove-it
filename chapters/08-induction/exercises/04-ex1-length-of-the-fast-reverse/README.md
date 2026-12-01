---
id: 08-04-ex1
tier: warm-up
minutes: 5
lesson: 08-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Length of the fast reverse

`revAcc xs acc` moves every element of `xs` onto the accumulator `acc`, so nothing is lost: the result is as long as both lists together. `RevAccLength.lean` proves this by induction on `xs`. The induction line already says `generalizing acc`, and the `nil` case is done.

1. Put the cursor on the `sorry` in the `cons` case and read the state. Note that `ih` starts with `∀ (acc : List α)`.
2. Open `revAcc` in the goal, and read which accumulator the recursive call now has.
3. Use `ih` at that accumulator, then turn the goal into arithmetic that `omega` can finish.

Repo path: `chapters/08-induction/exercises/04-ex1-length-of-the-fast-reverse/RevAccLength.lean`

Done when: `./prove check 08-04-ex1` prints "goal met: pass".
