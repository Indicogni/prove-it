---
id: rep-06
tier: rep
minutes: 10
lesson: 08-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# rep-06: induction with generalizing

**The skill.** When a function carries an accumulator, an induction on the list alone gives a hypothesis about one fixed starting value, and the step needs it at another one (`acc + t`). `induction ts generalizing acc` makes the hypothesis hold for every starting value (lesson 08-04). On paper: "we prove, for every `acc` at once, that …".

**The task.** `TipJar.lean` defines `tally`, a running total, and `total`, the plain sum. Prove `tally_eq` by induction on the tips with the starting amount generalized (the grader requires `induction`, and switches `fun_induction` off). In the `cons` case, `show` the goal with both definitions taken one step, then use the hypothesis. Then prove `tally_zero` from `tally_eq`. Try the induction without `generalizing` first and read the goal it leaves in the `cons` case: the hypothesis talks about `acc`, the goal about `acc + t`.

File: `drills/reps/06-induction-generalizing/TipJar.lean`

Done when: `./prove check rep-06` prints "goal met: pass".
