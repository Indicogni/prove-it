---
id: 32-05-ex2
tier: core
minutes: 8
lesson: 32-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Classes of a function

Every function gives an equivalence relation: two inputs are related when the function sends them to the same output. Lesson 32-05 met two of these, the minute buckets (`a / 60`) and the remainders (`a % n`). This file builds the relation for any `f : α → β`, as the setoid `kerSetoid f`, and a function on its classes, `classValue f`, made with `Quotient.lift`: the value of `f` on any element of the class.

Prove the three locked theorems in `KernelClasses.lean`. Lemmas of your own, if you want any, go in the `helpers` region.

1. `mk_eq_iff` (GAP `g1`): the class of `a` equals the class of `b` exactly when `f a = f b`.
2. `classValue_mk` (GAP `g2`): on the class of `a`, `classValue f` gives `f a`.
3. `classValue_injective` (GAP `g3`): two classes with the same value are the same class. A class is not yet the class of a named element; turn each one into one first.

`aesop`, `exact?`, `apply?` and `hint` are turned off for this item.

The file is `math/chapters/32-sets-and-functions/exercises/05-ex2-classes-of-a-function/KernelClasses.lean`.

Done when: `./prove check 32-05-ex2` prints "goal met: pass".
