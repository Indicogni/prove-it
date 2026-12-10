---
id: 41-03-ex4m
tier: stretch
minutes: 12
lesson: 41-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Sums of classes

`SumsOfClasses.lean` supplies the integers modulo 3 as a quotient type: the relation `sameRem3`, "same remainder on division by 3", its setoid `rem3Setoid`, and the type `Mod3`. You write addition of classes, a function of two classes at once, and prove what it does.

> `add3 x y` adds the classes `x` and `y`: add one member of each, and take the class of the sum.

1. Write the body of `add3` (region `s1`) with `Quotient.lift₂`, the two-argument lift lesson 41-03 showed for `add5`.
2. Prove `add3_mk` (what `add3` gives on two classes of integers) and `two_add_two` (one sum that wraps past 3, and one through a negative member).
3. Prove `add3_assoc`: adding classes is associative. Its `x`, `y` and `z` are classes, not yet classes of named integers.

Each equation of classes becomes, after `apply Quotient.sound` and a `show`, an equation of remainders such as `(a + b) % 3 = (a' + b') % 3`. `omega` finishes every remainder equation here; `norm_num` is not imported, and a lemma such as `Int.add_assoc` is refused as not introduced.

Every proof must stay within `propext` and `Quot.sound`. `aesop`, `exact?`, `apply?`, `hint` and `decide` are turned off for this item. If a locked theorem will not go through, change the definition, not the theorem.

The file is `math/chapters/41-under-the-hood/exercises/03-ex4m-sums-of-classes/SumsOfClasses.lean`.

Done when: `./prove check 41-03-ex4m` prints "goal met: pass".
