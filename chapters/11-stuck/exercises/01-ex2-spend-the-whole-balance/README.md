---
id: 11-01-ex2
tier: core
minutes: 8
lesson: 11-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Spend the whole balance

A wallet pays for a purchase when it holds enough credits and refuses it otherwise. A teammate wrote the payment `spend` as `if cost < balance then balance - cost else balance` (the comment above GAP `s1` quotes it; `<` is read "is less than"). Two promises are locked: `spend_ok`, a purchase the wallet can afford goes through, and `spend_refused`, a purchase it cannot afford leaves the balance as it was.

1. Before you write any proof, look for a counterexample to `spend_ok` for the teammate's code: a balance and a cost that meet its hypothesis `cost ≤ balance` and break its conclusion. Try small numbers, and think about where the guard and the hypothesis disagree. You can `#eval` the teammate's code in a scratch file of your own: the recipe is "A scratch file of your own" in IN YOUR EDITOR of lesson 11-01.
2. On the input you found, does the code do what you meant? Decide which kind of stuck this is, and fix what is wrong in GAP `s1`. The promises are locked.
3. Prove `spend_ok` and `spend_refused` in GAPs `g1` and `g2`, with `rw [spend, ite_eq_left …]` or `rw [spend, ite_eq_right …]` and `omega`. In `spend_refused`, the condition of the `if` is false, so first prove that it is false: `have hc : ¬ cost ≤ balance := by omega` (`¬` is read "not").
4. The two witnesses are supplied. One of them applies `spend_ok` at the input where the teammate's code went wrong.

File: `chapters/11-stuck/exercises/01-ex2-spend-the-whole-balance/SpendBoundary.lean`

Done when: `./prove check 11-01-ex2` prints "goal met: pass".
