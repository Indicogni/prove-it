---
id: 12-03-ex2
tier: core
minutes: 8
lesson: 12-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Refuse or pay

`tryWithdraw bal amt` returns `some (bal - amt)` when `amt ≤ bal`, and `none` otherwise, so it never hands back a junk balance. Lesson 12-01 proved the shape half of its specification, "whatever it returns is right", and showed that `stonewall`, which refuses everything, passes that half too. This exercise is the content half: it returns what it should.

1. Prove `tryWithdraw_pays`: with enough money (`amt ≤ bal`), it returns `some (bal - amt)`.
2. Prove `tryWithdraw_refuses`: without enough money (`bal < amt`, read "bal is less than amt"), it returns `none`.

Both proofs are blank. Look at the `if` inside `tryWithdraw`: its condition is the guard, and each theorem is about one branch. The two witnesses are supplied: they apply the theorems at a balance of 20 with withdrawals of 5 and of 100.

`stonewall` cannot satisfy `tryWithdraw_pays`. Ask yourself which of your two theorems a function that always pays would fail.

File: `chapters/12-honest-statements/exercises/03-ex2-refuse-or-pay/TryWithdraw.lean`

Done when: `./prove check 12-03-ex2` prints "goal met: pass".
