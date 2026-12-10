---
id: 41-00-ex2m
tier: core
minutes: 12
lesson: 41-00
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Addition modulo 7

`AddMod7.lean` supplies the numbers modulo 7 as a quotient type: the relation `sameRem7`, its setoid `mod7Setoid`, the type `Mod7`, and `cls a`, the class of `a`. You write addition of classes and prove the theorems that pin it down.

> `add7 x y` adds the classes `x` and `y`: add one member of each, and take the class of the sum.

1. Write the body of `add7` with `Quotient.lift₂`, as the lesson's `add5` did for 5. Build the class of the sum with `Quotient.mk mod7Setoid (a + b)`, not with `cls`: the theorems below are stated with `cls`, so the grader counts it as part of their statements and refuses a definition that uses it. The obligation has two related pairs: from `a₁ ≈ a₂` and `b₁ ≈ b₂`, the classes of `a₁ + b₁` and `a₂ + b₂` must be equal.
2. Prove `add7_cls` (what `add7` gives on two classes built from numbers) and `four_plus_five` (one sum that wraps past 7).
3. Prove `div_not_respected`: the quotient on division by 7, `a / 7`, cannot be read off a class. Assume the claim, then pick two numbers with the same remainder and different quotients.

If a locked theorem will not go through, change the definition, not the theorem.

File: `chapters/41-under-the-hood/exercises/00-ex2m-addition-mod-seven/AddMod7.lean`

Done when: `./prove check 41-00-ex2m` prints "goal met: pass".
