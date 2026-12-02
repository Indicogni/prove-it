---
id: 36-04-ex1
tier: warm-up
minutes: 5
lesson: 36-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# No subgroup of three

The square has eight symmetries. Prove that none of its subgroups has exactly three elements. The statement is locked:

```lean
theorem no_subgroup_of_three (H : Subgroup (DihedralGroup 4)) : Nat.card H ≠ 3 := by
```

`H` is any subgroup at all, so you cannot list the subgroups and check each one. Lagrange's theorem does the work for all of them at once.

1. `≠` means "equal implies `False`". Introduce the assumption that the size is 3.
2. Bring Lagrange's theorem for `H` into the context with `have`. Lesson 36-04 shows its `#check` card, `Subgroup.card_subgroup_dvd_card`.
3. Rewrite that fact with your assumption and with the size of the square's group (the card `DihedralGroup.nat_card`, shown in the lesson beside `DihedralGroup.card`: pick the one whose left side matches `Nat.card`), so that it is a claim about two numerals.
4. Close the goal with `omega` (lesson 07-05): it decides claims about natural numbers that use `+`, numerals and divisibility by a numeral.

The file is `math/chapters/36-structures-and-blueprints/exercises/04-ex1-no-subgroup-of-three/NoSubgroupOfThree.lean`.

Done when: `./prove check 36-04-ex1` prints "goal met: pass".
