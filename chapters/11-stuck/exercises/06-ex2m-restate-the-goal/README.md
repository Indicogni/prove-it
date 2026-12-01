---
id: 11-06-ex2m
tier: core
minutes: 8
lesson: 11-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Restate the goal

The file defines parity with two course definitions: `isEven n` means `n % 2 = 0` and `isOdd n` means `n % 2 = 1` (`%` is read "mod"; `∣` is read "divides", typed `\mid`). `omega` handles `%` and `∣` by a numeral, but it does not look inside a definition of yours. Lesson 11-06's `demos/RestateEven.lean` shows what happens when only half of a goal is restated.

1. For each of the four claims, write the goal again with the definitions replaced by what they mean, using `show`. Include the hypotheses: restate the whole implication, `show … → …`, before any `intro`.
2. Close each restated goal with `omega`.
3. This item turns off `unfold`, `rw`, `rwa`, `simp`, `simp_all`, `simpa` and `grind`, so that the restatement is yours. If `show` refuses your form, it is not the same claim: read the two forms in its message side by side.

File: `chapters/11-stuck/exercises/06-ex2m-restate-the-goal/RestateTheGoal.lean`

Done when: `./prove check 11-06-ex2m` prints "goal met: pass".
