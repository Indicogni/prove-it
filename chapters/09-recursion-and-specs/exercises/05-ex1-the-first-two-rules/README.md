---
id: 09-05-ex1
tier: warm-up
minutes: 5
lesson: 09-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The first two rules

`insert_sorted` says that inserting into a sorted list gives a sorted list. Its proof starts with `induction h`, one case per rule of `Sorted`. The case of the third rule, `cons`, is done: read it first. Then fill the three GAPs.

1. Case `nil`: the list was empty, so the goal is about `insert x []`. Which rule proves that a list with one element is sorted?
2. Case `single`, `case isTrue`: `unfold insert` and `split` are done, and `split` named its two cases `isTrue` and `isFalse`. In this one `x ≤ y` holds, and `x` goes in front of `y`. Which rule builds `Sorted [x, y]`, and what does it need? `split` added the test as a hypothesis whose name you cannot type; `(by assumption)` finds it.
3. Case `single`, `case isFalse`: `x ≤ y` is false, so `y` stays in front. You may unfold the `insert x []` that is left (`exact` also sees through it), then build `Sorted [y, x]`. This time `y ≤ x` is not a hypothesis: derive it from the one you have.

The file ends with a witness: `insert_sorted` applied to a proof of `Sorted [1, 3]` built by the rules. `./prove check` proves it once your cases are done.

The file is `chapters/09-recursion-and-specs/exercises/05-ex1-the-first-two-rules/InsertEasy.lean`.

Done when: `./prove check 09-05-ex1` prints "goal met: pass".
