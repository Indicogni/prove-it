---
id: 36-03-ex1
tier: warm-up
minutes: 6
lesson: 36-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Rotations in the kernel

Two short proofs, one for each half of lesson 36-03: a kernel, then the tactic for sums.

The file is `math/chapters/36-structures-and-blueprints/exercises/03-ex1-rotations-in-the-kernel/RotationsInTheKernel.lean`. It supplies the flip detector `isFlip` of the lesson, which sends each rotation to `1` and each flip to `-1`.

1. `rotation_in_ker` (GAP `g1`): every rotation `r i` lies in the kernel of `isFlip`. Read the `#check` card of `MonoidHom.mem_ker` in `math/chapters/36-structures-and-blueprints/demos/KernelCards.lean`, use it to restate the goal as an equation, and look at what is left: `isFlip` applied to a rotation, by its definition. The proof must cite `MonoidHom.mem_ker`.
2. `double_add` (GAP `g2`): in an additive group where `x + y = y + x`, the double of `x + y` is the double of `x` plus the double of `y`. This is the field `map_add'` of the doubling map in `examples/ClockHom.lean`. The proof must use `abel`.

The last theorem, `double_add_witness`, is supplied: it applies your `double_add` in the integers, which shows that its assumptions can hold.

Done when: `./prove check 36-03-ex1` prints "goal met: pass".
