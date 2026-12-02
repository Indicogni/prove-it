---
id: 04-02-ex2m
tier: core
minutes: 8
lesson: 04-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The bounds of a common divisor

A common divisor of `a` and `b` divides both. Prove that a common divisor `d` of two positive numbers is positive and at most each of them, given `ha : 0 < a`, `hb : 0 < b`, `hda : d ∣ a` and `hdb : d ∣ b` (`∣` is read "divides", typed `\mid`). The statement is `0 < d ∧ d ≤ a ∧ d ≤ b`. It is why two positive numbers have a greatest common divisor: their common divisors lie between 1 and the smaller of them, so there are only finitely many.

Both `constructor` lines and every `·` bullet are supplied. Fill the three GAPs, one per goal.

1. Before you write anything, put the cursor at the end of the first `constructor` line and count the goals. `∧` groups to the right, so the statement is `0 < d ∧ (d ≤ a ∧ d ≤ b)`.
2. GAP `g1`, in the first bullet: a divisor of a positive number is positive. The library fact from this lesson says exactly that.
3. GAPs `g2` and `g3`, in the bullets nested under the second one: that bullet's goal is itself a conjunction, and the supplied `constructor` splits it. Put the cursor in each nested bullet and read its goal. Both close with the library fact from lesson 04-01, each with its own pair of hypotheses.

The `#check` cards are in `chapters/04-the-proof-state/demos/LibraryCards.lean`. `trivial` is turned off for this item. The theorem `common_divisor_bounds_witness` at the end of the file applies yours to concrete numbers; `./prove check` proves it once your proof is done.

This is the math variant. The code variant, 04-02-ex2, practises the same skill on the share service; do either.

Repo path: `chapters/04-the-proof-state/exercises/02-ex2m-common-divisor/CommonDivisorCore.lean`

Done when: `./prove check 04-02-ex2m` prints "goal met: pass".
