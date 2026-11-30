---
id: 04-02-ex2m
tier: core
minutes: 8
lesson: 04-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A common divisor of three

A number that divides each of `a`, `b` and `c` is a common divisor of all three. Prove that `a` is one, given `hab : a ∣ b` and `hbc : b ∣ c` (`∣` is read "divides", typed `\mid`). The statement is `a ∣ a ∧ a ∣ b ∧ a ∣ c`.

Both `constructor` lines and every `·` bullet are supplied. Fill the three GAPs, one per goal.

1. Before you write anything, put the cursor at the end of the first `constructor` line and count the goals. `∧` groups to the right, so the statement is `a ∣ a ∧ (a ∣ b ∧ a ∣ c)`.
2. GAP `g1`, in the first bullet: every number divides itself. One of the two library facts from lesson 03-04 says exactly that.
3. GAPs `g2` and `g3`, in the bullets nested under the second one: that bullet's goal is itself a conjunction, and the supplied `constructor` splits it. Put the cursor in each nested bullet and read its goal. One is a hypothesis; the other needs the second library fact from lesson 03-04.

`trivial` is turned off for this item. The theorem `common_divisor_three_witness` at the end of the file applies yours to concrete numbers; `./prove check` proves it once your proof is done.

This is the math variant. The code variant, 04-02-ex2, practises the same skill on the share service; do either.

Repo path: `chapters/04-the-proof-state/exercises/02-ex2m-common-divisor/CommonDivisorCore.lean`

Done when: `./prove check 04-02-ex2m` prints "goal met: pass".
