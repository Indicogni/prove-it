---
id: 11-mx
tier: mixed
minutes: 15
lesson: 11-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Two batches, one running sum

The billing job adds up a day's charges the way a loop would: `sumAcc xs acc` walks the list `xs`
once and adds each charge to a running sum `acc`. The daily report adds them up the plain way,
with `total`. When the job reads two batches back to back, `xs ++ ys`, and starts its running sum
at zero, it must agree with the report's two totals added together.

1. Read `sumAcc_append` in the file. Then try the first proof that comes to mind, and when it is
   stuck, read the stuck goal before you change anything: what does it ask, what do the
   hypotheses give you, and is the trouble in the statement, in what you carry from step to step,
   or in a fact that is missing?
2. State what you need in the `helpers` region, prove it there, and finish `sumAcc_append` from
   it. The statement of `sumAcc_append` is locked; your helpers may say more than it does.
3. Delete the `-- GAP` marker when you are done.

File: `chapters/11-stuck/exercises/mx-two-lists-one-running-sum/RunningSum.lean`

Done when: `./prove check 11-mx` prints "goal met: pass".
