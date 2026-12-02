---
id: 36-04-ex2
tier: core
minutes: 8
lesson: 36-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Units modulo ten

Prove that every unit modulo 10, raised to the fourth power, is `1`. A unit modulo 10 is a residue with an inverse: 1, 3, 7 and 9. The statement is locked:

```lean
theorem units_mod_ten (a : (ZMod 10)ˣ) : a ^ 4 = 1 := by
```

`(ZMod 10)ˣ` is read "the units of `ZMod 10`". It is a group, so Lagrange's corollary `pow_card_eq_one` from lesson 36-04 applies to it once the exponent is the size of that group. Lesson 36-04 also says how Mathlib counts the units modulo `n`: Euler's totient, `Nat.totient n`.

1. In the `helpers` region, state and prove a theorem named `totient_ten`: Euler's totient of 10 is 4. Write the totient as `Nat.totient 10`.
2. Prove `units_mod_ten` (GAP `g1`) through Lagrange's corollary: make the exponent the number of units modulo 10, then cite the corollary.

The grader checks that your proof of `units_mod_ten` names `totient_ten` and `pow_card_eq_one`. `decide` is refused everywhere in this exercise, your helpers included: the exercise is the route through Lagrange, not a computation over the four units. A hidden check reads your helper's statement back, so it must be the claim of step 1.

If you state the number of units yourself, write `Units (ZMod 10)`: the grader does not yet accept `ˣ` in your lines.

The file is `math/chapters/36-structures-and-blueprints/exercises/04-ex2-units-mod-ten/UnitsModTen.lean`.

Done when: `./prove check 36-04-ex2` prints "goal met: pass".
