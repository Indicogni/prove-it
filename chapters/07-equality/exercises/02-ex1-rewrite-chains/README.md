---
id: 07-02-ex1
tier: warm-up
minutes: 5
lesson: 07-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Rewrite chains

Three short rewrites. The first theorem, `zero_add_rw`, is worked for you: `rw [Nat.zero_add]` finds `0 + n` in the goal, replaces it by `n`, and the `rfl` that `rw` tries at the end closes `n = n`. Read it, then fill the three GAPs.

1. `add_zero_comm`: the goal is `a + b + 0 = b + a`. Drop the `+ 0` with one library rule, then swap the operands with another, both in one `rw [ … , … ]` list. The order matters: each rule searches the goal the previous one left.
2. `back`: the hypothesis `h : a = b` is a rewrite rule too. Use it so that both sides become the same text. Either direction works; try both.
3. `turn`: `h` says `a = 2 * b`, and the goal is the same equation with its sides swapped. Turn the goal round with `symm`, then use `h`.

`exact` would close some of these without the move this item practises, so the check asks for `rw` in the first two and `symm` in the third.

The file is `chapters/07-equality/exercises/02-ex1-rewrite-chains/RewriteChains.lean`.

Done when: `./prove check 07-02-ex1` prints "goal met: pass".
