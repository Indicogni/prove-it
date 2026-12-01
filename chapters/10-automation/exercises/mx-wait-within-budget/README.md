---
id: 10-mx
tier: mixed
minutes: 10
lesson: 10-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Wait within budget

A retry schedule is a list of delays in milliseconds, and `totalWait` adds them up. The client's
rule is that no single delay may be above 10 ms. Prove what that rule buys: the whole schedule
then waits at most 10 ms per delay.

1. Read `totalWait_le` in the file. Its hypothesis `h` says something about every element of
   `xs`; the conclusion is about the sum of all of them.
2. Prove it for every schedule `xs`. Before each tactic, put the cursor after the previous one and
   read what the hypotheses say now, in particular which list `h` is about and what the induction
   hypothesis asks for before it gives you anything.
3. The witness `totalWait_le_witness` below the theorem applies it to one concrete schedule. It must
   keep passing.

File: `chapters/10-automation/exercises/mx-wait-within-budget/WaitBudget.lean`

Done when: `./prove check 10-mx` prints "goal met: pass".
