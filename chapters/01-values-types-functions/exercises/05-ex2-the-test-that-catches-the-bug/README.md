---
id: 01-05-ex2
tier: core
minutes: 8
lesson: 01-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The test that catches the bug

A teammate wrote `averageBuggy a b` as `a + b / 2`. They meant the average of `a` and `b`, rounded down, which is `(a + b) / 2`, the supplied `average`. Division binds tighter than addition (lesson 01-01), so only `b` is halved. Their one test passed, and they shipped it.

1. Find two numbers `passA` and `passB` where `averageBuggy` and `average` give the same answer: a passing test that hides the bug. `passA` may not be 0: with `a` = 0 the two formulas agree for every `b`, so that test hides nothing about how the bug behaves. Ask for which other `a` the bug can still hide, and work it out on paper first.
2. Find two numbers `failA` and `failB` where they differ: the test that catches the bug.
3. Prove `buggy_4_7`, a test that records what `averageBuggy` really returns at 4 and 7. One step after `by`: `rfl` or `decide`.
4. In each GAP, replace `sorry` with your answer and delete the `-- GAP` marker at the end of that line. Leave the lines that start with `-- >>>` and `-- <<<` as they are; only the GAP regions are yours. Write plain numbers: the point is that you find the inputs.
5. Run the check below.

What the hidden checks evaluate: `passA` is not 0, `averageBuggy passA passB == average passA passB` must be `true`, and `averageBuggy failA failB != average failA failB` must be `true` (`!=` is read "is not equal to"). The check also compares the statement of `buggy_4_7` with the one supplied.

You can also work in the browser version (the live link on this exercise's card): add `#eval averageBuggy 4 7` below the definitions to try inputs. The browser runs the playground's own Lean; the verdict comes from `./prove`.

Repo path: `chapters/01-values-types-functions/exercises/05-ex2-the-test-that-catches-the-bug/AverageBug.lean`

Done when: `./prove check 01-05-ex2` prints "goal met: pass".
