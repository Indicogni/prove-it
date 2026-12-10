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

To pick a branch, give `simp` the definition and the guard: `simp [tryWithdraw, h]` unfolds `tryWithdraw`, uses `h` to decide the condition of the `if` (true for the paying theorem, false for the refusing one), keeps the branch that condition selects, and closes the goal; it works for both theorems. If you prefer to see the two cases, `unfold tryWithdraw`, then `by_cases hle : amt ≤ bal`: in the case that contradicts `h`, `omega` closes the goal, and in the other `simp [hle]` picks the branch. The lemmas `ite_eq_left` and `ite_eq_right` (lesson 11-01) and the tactic `split` (lesson 09-03) are not on every path to this lesson, so the check refuses them here.

`stonewall` cannot satisfy `tryWithdraw_pays`. Ask yourself which of your two theorems a function that always pays would fail.

File: `chapters/12-honest-statements/exercises/03-ex2-refuse-or-pay/TryWithdraw.lean`

Done when: `./prove check 12-03-ex2` prints "goal met: pass".
