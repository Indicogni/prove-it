---
id: 11-05-ex2
tier: core
minutes: 8
lesson: 11-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The print queue

A shared printer keeps three counters: jobs `added`, jobs `printed`, and jobs `waiting`. A batch of `k` jobs can arrive (`Event.add k`), or the printer prints one waiting job (`Event.print`); printing with nothing waiting changes nothing. The claim is `printed_le_added`: no run prints more jobs than were added.

Before you write anything, try the claim in your head the way lesson 11-05 tried the tracker. In the print case with a job waiting, the hypothesis would say `printed ≤ added` and the goal `printed + 1 ≤ added`. Write down one state, as three numbers, that satisfies the hypothesis, has a job waiting and breaks the goal. Can a real run reach it?

The file proves a stronger claim first, `printed_add_waiting`: every job added is printed or still waiting. Its induction, the split on the event and the `by_cases` line are supplied. `examples/TrackerStrong.lean` from the lesson is the model.

1. GAP g1 (a batch arrives): open one step of `run` and `step` with `simp only`, then finish with arithmetic and `ih`.
2. GAP g2 (a job is waiting): the same, and tell `simp only` which branch of the `if` to take, with `ite_eq_left h`.
3. GAP g3 (nothing is waiting): the same with `ite_eq_right h`.
4. GAP g4: derive `printed_le_added` from `printed_add_waiting` in two lines.

The file is `chapters/11-stuck/exercises/05-ex2-the-print-queue/PrintQueue.lean`. A math variant of the same skill is `11-05-ex2m`; do either.

Done when: `./prove check 11-05-ex2` prints "goal met: pass".
