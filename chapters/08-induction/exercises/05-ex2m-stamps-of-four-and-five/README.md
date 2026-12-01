---
id: 08-05-ex2m
tier: core
minutes: 8
lesson: 08-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Stamps of four and five

`postage` says that every amount from 8 on can be paid with stamps of 3 and 5. It is proved for you by strong induction: the base cases 8, 9 and 10 by hand, then a step that takes one 3 off and asks the hypothesis about `n - 3`.

1. Read `postage`. Note why it needs exactly three base cases: the step reaches back three, so the three smallest amounts, 8, 9 and 10, are done by hand; from 11 on, the amount three below is at least 8.
2. Prove `stamps45`: every amount from 12 on can be paid with stamps of 4 and 5. Use strong induction, `induction n using Nat.strongRecOn`, as `postage` does: choose how far back the step reaches, then write the base cases it needs. Find each base case's stamps on paper first. An ordinary induction that trades stamps also proves the claim, but it skips the choice this item practises, so it is refused here; `/` and `%` are refused too, so no closed formula for the stamps.
3. `stamps45_witness` applies your theorem at 12, so it checks once `stamps45` is proved.

The file is `chapters/08-induction/exercises/05-ex2m-stamps-of-four-and-five/Stamps45.lean`.

Done when: `./prove check 08-05-ex2m` prints "goal met: pass".
