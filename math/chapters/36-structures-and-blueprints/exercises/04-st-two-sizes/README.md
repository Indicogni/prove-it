---
id: 36-04-st
tier: read-state
minutes: 6
lesson: 36-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Two sizes

A teammate stated Lagrange's theorem with `Fintype.card` and handed the proof to Mathlib. Their file is `math/chapters/36-structures-and-blueprints/demos/FintypeCardLagrange.lean`. Read what Lean says about it: open the file in your editor, or run

```sh
./prove check math/chapters/36-structures-and-blueprints/demos/FintypeCardLagrange.lean
```

Then read the cards in `demos/LagrangeCards.lean` and `demos/SizeCards.lean` in the same folder. Each `#check` card is the comment above a `#guard_msgs` line: the name of a library fact and its statement, as Lean prints it.

Answer three questions in `ANSWERS.toml`, between the quotes:

1. `missing_instance`: the instance Lean could not find in the teammate's file, written as Lean prints it.
2. `lagrange_size`: the size function in the statement of `Subgroup.card_subgroup_dvd_card`, the one Mathlib's Lagrange uses.
3. `infinite_size`: the value of `Nat.card ℤ`, the size Mathlib gives the integers. Write the number.

File: `math/chapters/36-structures-and-blueprints/exercises/04-st-two-sizes/ANSWERS.toml`

Done when: `./prove check 36-04-st` prints "goal met: every answer matches the protected answers".
