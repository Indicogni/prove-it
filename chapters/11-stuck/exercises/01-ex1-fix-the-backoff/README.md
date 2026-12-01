---
id: 11-01-ex1
tier: warm-up
minutes: 8
lesson: 11-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Fix the backoff

A client retries a failed request after a wait, and doubles the wait before each new try, but it must never wait longer than `maxDelay` milliseconds. A teammate wrote the step `nextDelay` as `if delay ≤ maxDelay then 2 * delay else maxDelay` (the comment above GAP `s1` quotes it). Three promises are locked: `nextDelay_le`, the wait never passes the ceiling; `nextDelay_doubles`, while twice the delay fits under the ceiling the wait doubles; and `nextDelay_capped`, when twice the delay would pass the ceiling the wait is the ceiling.

1. In GAP `s1`, replace `sorry` with the teammate's version, as written.
2. In GAP `g1`, prove `nextDelay_le` the way lesson 11-01 proves the refund: `by_cases hc : delay ≤ maxDelay`, then `rw [nextDelay, ite_eq_left hc]` in the first case and `rw [nextDelay, ite_eq_right hc]` in the second, then `omega` in each.
3. Run `./prove check 11-01-ex1`. One `omega` stops. Read its `where` lines to see which letter is which variable, then pick small numbers that satisfy every constraint. Evaluate the teammate's step on them in your head, or with `#eval` in a scratch file of your own (the recipe is "A scratch file of your own" in IN YOUR EDITOR of lesson 11-01; a line added to this file outside the GAPs fails the check).
4. Ask the questions of figure I58 in order. Is the promise false for the teammate's code? On that input, does the code do what the comment above `nextDelay` says? Fix whatever is wrong. The promises are locked: Lean refuses any change to their statements. After you fix the guard, change the `by_cases` condition in `g1` to the new guard, so that `ite_eq_left hc` matches the `if` again: `ite_eq_left` needs a proof of the very condition the `if` tests.
5. Prove `nextDelay_doubles` in GAP `g2` and `nextDelay_capped` in GAP `g3`. In `g3`, `ite_eq_right` needs a proof that the guard fails; `(by omega)` builds one from `h`. Their witnesses, which apply them to a wait of 3 and a wait of 6 under a ceiling of 10, are supplied.

File: `chapters/11-stuck/exercises/01-ex1-fix-the-backoff/BackoffGuard.lean`

Done when: `./prove check 11-01-ex1` prints "goal met: pass".
