---
id: 12-03-ex1
tier: warm-up
minutes: 5
lesson: 12-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Guard the withdrawal

The starter defines `withdraw bal amt := bal - amt` on `Nat`, where taking more than the balance leaves 0, a junk value. It proves `withdraw_conserves` for you: with the guard `amt ≤ bal`, what is left plus the amount taken is the old balance.

1. Prove `withdraw_taken`: with the same guard, the balance goes down by exactly `amt`, so `bal - withdraw bal amt = amt`. The worked proof of `withdraw_conserves` is your model.
2. Prove `withdraw_taken_unguarded_fails`: without the guard, the same claim is false. Assume the claim for every pair of numbers, use it at one overdraft, and look at what it says there.

The witness `withdraw_taken_witness` is supplied. It applies `withdraw_taken` at a balance of 20 and a withdrawal of 5, where the guard holds, so the check knows the guarded statement is about at least one real withdrawal.

File: `chapters/12-honest-statements/exercises/03-ex1-guard-the-withdrawal/GuardedWithdraw.lean`

Done when: `./prove check 12-03-ex1` prints "goal met: pass".
