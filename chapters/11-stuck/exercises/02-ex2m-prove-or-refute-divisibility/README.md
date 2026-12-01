---
id: 11-02-ex2m
tier: core
minutes: 8
lesson: 11-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Prove or refute divisibility

Three claims about divisibility on the natural numbers. `a ∣ b` is read "a divides b" and typed `\mid` (not the ASCII bar `|`): some `k` has `b = a * k`. Each claim comes with its negation (the same statement after `¬`), and exactly one statement of each pair is true.

1. For each claim, look for a counterexample first: small numbers, 0 and 1, equal values. `decide` settles divisibility of fixed numbers, so you can test a candidate with `example : ¬ 2 ∣ 1 := by decide` in a scratch file of your own (the recipe is "A scratch file of your own" in IN YOUR EDITOR of lesson 11-01); a line added to this file outside the GAPs fails the check.
2. If you find an input that meets the claim's hypothesis and breaks its conclusion, prove the `_neg` slot: `intro h`, apply `h` to your input (with `(by decide)` for the hypothesis, if the claim has one), and refute the result with `absurd` and `decide`.
3. If you find none, prove the claim. `Nat.dvd_trans` (lesson 03-04) chains two divisibilities, and a divisibility with a factor you can name is an anonymous constructor (lesson 06-04).
4. Leave the other slot of each pair exactly as shipped, with its `sorry -- GAP` line.

If you fill both slots of a pair, the check names the false one and asks you to restore its GAP marker.

Repo path: `chapters/11-stuck/exercises/02-ex2m-prove-or-refute-divisibility/DivisorClaims.lean`

Done when: `./prove check 11-02-ex2m` prints "goal met: pass".
