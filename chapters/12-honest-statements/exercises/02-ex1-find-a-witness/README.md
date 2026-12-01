---
id: 12-02-ex1
tier: warm-up
minutes: 5
lesson: 12-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Find a witness

Two checks on the rate limiter's rules are worked for you: `cap500_witness` names a rate and a burst that meet the fixed rules, and `cap80_clash` proves that the original rules clash. A second service has new rules: a rate from 60 to 70, a burst of at least three times the rate, and a burst of at most 200.

1. Prove `new_rules_witness`: choose one rate and one burst that meet all four rules at once, and let `decide` check them, in the shape of `cap500_witness`. Not every rate in the range works; if `decide` reports the rules false at your values, read which part failed and choose again.
2. A teammate's variant drops the upper limit on the rate and caps the burst at 150. Prove `new_cap_clash`: no rate and burst meet its three rules. `cap80_clash` shows the shape.

File: `chapters/12-honest-statements/exercises/02-ex1-find-a-witness/Witnesses.lean`

Done when: `./prove check 12-02-ex1` prints "goal met: pass".
