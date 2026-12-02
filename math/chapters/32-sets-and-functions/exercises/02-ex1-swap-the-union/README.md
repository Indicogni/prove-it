---
id: 32-02-ex1
tier: warm-up
minutes: 5
lesson: 32-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Swap the union

The file starts with a worked inclusion, `inter_swap_sub`: every element of `s ∩ t` is in `t ∩ s`. Its proof takes the membership apart with one `rintro` pattern and builds the new membership with an anonymous constructor. Adapt it twice.

1. `union_swap_sub`: every element of `s ∪ t` is in `t ∪ s`. Membership in a union is an "or", so the pattern has one alternative per side, and each case picks a side of the goal.
2. `diff_sub_self`: every element of `s \ t` is in `s`. Membership in a difference is an "and" whose second half is "not in `t`". You need only the first half.

`aesop`, `tauto`, `simp` and the search tactics are turned off here: the point is the chase.

Repo path: `math/chapters/32-sets-and-functions/exercises/02-ex1-swap-the-union/UnionSwap.lean`

Done when: `./prove check 32-02-ex1` prints "goal met: pass".
