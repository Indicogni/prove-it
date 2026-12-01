---
id: 12-02-ex2m
tier: core
minutes: 8
lesson: 12-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Remainders that clash

A lemma from a number theory problem set assumes that `n` is a multiple of 3 (`3 ∣ n`, read "3 divides n") and that `n` leaves remainder 7 on division by 15 (`n % 15 = 7`, read "n mod 15 is 7"). Every corollary of it built. That is the warning sign.

1. Prove `remainders_clash`: no natural number meets both hypotheses. On paper first: a number that leaves remainder 7 on division by 15 is `15 * k + 7` for some `k`; what remainder does it leave on division by 3?
2. The corrected lemma asks about a multiple of 3 that leaves remainder 1 on division by 5. Prove `remainders_fixed`: such a number leaves remainder 6 on division by 15.
3. Write the witness `remainders_fixed_witness`. Its statement is the conclusion of `remainders_fixed` at one number: read it off, check on paper that it is a multiple of 3 and leaves remainder 1 on division by 5, then apply `remainders_fixed` to it, with one `by decide` for each hypothesis (`h3`, then `h5`).

File: `chapters/12-honest-statements/exercises/02-ex2m-remainders-that-clash/Remainders.lean`

Done when: `./prove check 12-02-ex2m` prints "goal met: pass".
