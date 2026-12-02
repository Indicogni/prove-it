---
id: 25-04-ex1
tier: warm-up
minutes: 5
lesson: 25-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Count the errors

A request log keeps the HTTP status code of every response, and a dashboard counts the server errors: codes of 500 and above. The file defines the count twice. `countErrors` is the spec: it looks at one code, adds 1 or 0, and waits for the count of the rest of the log. `countErrorsAcc` is a loop that carries the count so far in `acc`, and `countErrorsTR` starts it at `0`. The `@[csimp]` theorem at the end will let compiled code run the loop wherever it calls `countErrors`, once you have proved it.

1. In GAP `g1`, prove `countErrorsAcc_eq`: the loop started from any count `acc` returns `acc` plus the spec's count. The loop changes `acc` at every step, so start the induction with `acc` left free, as lesson 25-04 did for the checksum.
2. In the `cons` case, the `if` of the loop and the `if` of the spec test the same code. Unfold both definitions, use the induction hypothesis, then settle both branches of the `if`.
3. In GAP `g2`, prove `countErrors_eq_countErrorsTR`. The goal is an equation between two functions; turn it into one about a single log, then use your lemma at count `0`.

File: `chapters/25-refinement/exercises/04-ex1-count-the-errors/CountErrors.lean`

The check refuses `fun_induction`, `induction … using` and the generated principle `countErrorsAcc.induct` here: each would generalize the accumulator for you, and this item practises generalizing it by hand.

Done when: `./prove check 25-04-ex1` prints "goal met: pass".
