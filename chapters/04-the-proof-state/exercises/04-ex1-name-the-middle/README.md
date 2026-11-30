---
id: 04-04-ex1
tier: warm-up
minutes: 5
lesson: 04-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Name the middle

Divisibility on natural numbers chains: if a divides b and b divides c, then a divides c. The library fact for one such join is `Nat.dvd_trans`.

1. Read the worked proof at the top of the file, an `example` (a proof without a name). It has three links, `a ∣ b`, `b ∣ c` and `c ∣ d`. Its first line names the middle fact, `hac : a ∣ c`, with `have`; its last line joins `hac` to the third link.
2. Finish `dvd_chain_four`, which has four links and must reach `a ∣ e`. The first named fact, `hac : a ∣ c`, is supplied. Fill the one GAP: name the next fact, `had : a ∣ d`, with a second `have`, then join it to the last link.

The theorem at the end of the file is a witness, as in 04-01-ex1: it applies yours to concrete numbers, and `./prove check` proves it once your proof is done.

Repo path: `chapters/04-the-proof-state/exercises/04-ex1-name-the-middle/NameTheMiddle.lean`

Done when: `./prove check 04-04-ex1` prints "goal met: pass".
