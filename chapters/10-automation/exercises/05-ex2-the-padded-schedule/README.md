---
id: 10-05-ex2
tier: core
minutes: 8
lesson: 10-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The padded schedule

A retry schedule is a list of delays in milliseconds, and `totalWait` adds them up. The file proves, for you, that doubling every delay doubles the total wait: `totalWait_doubleDelays`, the doubled schedule of lesson 10-05. A teammate now wants to add the same padding, `pad` milliseconds, to every delay.

1. Read the worked proof of `totalWait_doubleDelays`. Put the cursor at the end of its `simp only` line and read what is left for `omega`.
2. Prove `totalWait_padDelays`: padding every delay adds `pad * ds.length` to the total wait. Start from a copy of the worked proof and change what the new statement needs.
3. If `omega` fails, read its report as lesson 10-05 does: list the atoms in its `where` lines, and find the two that should be the same number. The goal has `pad * (d :: ds).length` and `ih` has `pad * ds.length`: rewrite the length of a cons first (lesson 10-01), then multiply out, and run `omega` again. Multiplying out alone changes nothing, because `pad * (d :: ds).length` is not yet a product of a sum.

File: `chapters/10-automation/exercises/05-ex2-the-padded-schedule/PaddedSchedule.lean`

Done when: `./prove check 10-05-ex2` prints "goal met: pass".
