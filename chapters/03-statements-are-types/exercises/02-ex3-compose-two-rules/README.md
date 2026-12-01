---
id: 03-02-ex3
tier: stretch
minutes: 10
lesson: 03-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Compose two rules

Proofs of arrows are functions, so they compose like functions: the output of one becomes the input of the next. Fill the three GAPs, each with one term.

1. `chain`: from `f : p → q` and `g : q → r`, prove `p → r`. Write a function that takes a proof of `p`, feeds it to `f`, and feeds the result to `g`.
2. `fan_out`: from `f : p → q` and `g : p → r`, prove `p → q ∧ r`. Take a proof of `p` and build the pair from both rules.
3. `even_ladder`: prove that if `n` is even, then so are `n + 2`, `n + 4` and `n + 8`. The `∧` groups to the right: `a ∧ b ∧ c` means `a ∧ (b ∧ c)`, a pair whose second half is itself a pair. Angle brackets accept the three parts in a row, `⟨x, y, z⟩`, and nest them for you.

`trivial` is turned off for this item.

The witnesses at the end of the file apply `chain` and `fan_out` to real parity steps (`even_add_two`), and `even_ladder` to `0`.

Repo path: `chapters/03-statements-are-types/exercises/02-ex3-compose-two-rules/ComposeRules.lean`

Done when: `./prove check 03-02-ex3` prints "goal met: pass".
