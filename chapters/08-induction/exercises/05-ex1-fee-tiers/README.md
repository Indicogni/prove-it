---
id: 08-05-ex1
tier: warm-up
minutes: 5
lesson: 08-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Fee tiers

`fee` charges 5 under 100, 10 under 1000 and 20 from 1000 on. `fee_le` is worked for you: `fun_cases fee amount` gives one case per branch of the `if`, and `omega` closes each one.

1. Read `fee_small`: a payment under 100 costs 5. The line `fun_cases fee amount` is supplied, and the first case is closed with `rfl`.
2. Put the cursor in the second case. Its goal asks for an equation between two different numbers, which no step can prove. Read the rest of the case: the hypotheses above the goal say which branch of `fee` this case is, and one of them clashes with `h`. Close the case (GAP g1).
3. Do the same for the third case (GAP g2).

The file is `chapters/08-induction/exercises/05-ex1-fee-tiers/FeeTiers.lean`.

Done when: `./prove check 08-05-ex1` prints "goal met: pass".
