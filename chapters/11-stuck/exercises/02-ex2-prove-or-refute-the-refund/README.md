---
id: 11-02-ex2
tier: core
minutes: 8
lesson: 11-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Prove or refute the refund

The file copies `refundFixed`, the corrected refund of lesson 11-01: it adds `amount` credits to a wallet holding `balance` when the new balance stays within `cap`, and otherwise fills the wallet to `cap`. A teammate wrote three claims about it. Each claim comes with its negation (the same statement after `¬`), and exactly one statement of each pair is true.

1. For each claim, look for a counterexample first, as lesson 11-02 does: edge values (0, equal values, an amount that crosses the cap) and a balance that starts above the cap. `#eval` candidates in a scratch file of your own (the recipe is "A scratch file of your own" in IN YOUR EDITOR of lesson 11-01); a line added to this file outside the GAPs fails the check.
2. If you find an input that meets the claim's hypothesis and breaks its conclusion, prove the `_neg` slot: `intro h`, apply `h` to your input, and refute the result with `absurd` and `decide`.
3. If you find none, prove the claim with the moves lesson 11-01 used on the refund: `intro` the variables, split on the guard of the `if` with `by_cases`, and rewrite each case with `ite_eq_left` or `ite_eq_right` before `omega` or `exact`.
4. Leave the other slot of each pair exactly as shipped, with its `sorry -- GAP` line.

If you fill both slots of a pair, the check names the false one and asks you to restore its GAP marker.

Repo path: `chapters/11-stuck/exercises/02-ex2-prove-or-refute-the-refund/RefundClaims.lean`

Done when: `./prove check 11-02-ex2` prints "goal met: pass".
