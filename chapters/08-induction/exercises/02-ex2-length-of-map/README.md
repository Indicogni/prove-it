---
id: 08-02-ex2
tier: core
minutes: 8
lesson: 08-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The length of a map

`map f xs` applies the function `f` to every element of the list `xs`, in order. Code that formats a list of records with `map` relies on getting one output per input. Prove it: `map` keeps the length.

1. Read the model in the file: the proof of `length_append` from the lesson, complete. It inducts on the list that the function takes apart, opens the definitions with `rw`, then uses the hypothesis.
2. Read the definition of `map`. Which list does it take apart?
3. Prove `length_map` in GAP `g1`, with the same recipe: induction on that list, one case per constructor.
4. In the `nil` case, open `length` on both sides too: `rw [map, length, length]`. After `rw [map]` Lean prints the goal as `length [] = length []`, which looks like one term twice, but it is not. The left `[]` is the empty list of outputs, a `List β`; the right `[]` is the empty list of inputs, a `List α`. Lean hides that type, and `rw` closes a goal only when its two sides are the same term, hidden parts included. Opening `length` turns each side into `0`, and `0 = 0` is one term twice.

The file is `chapters/08-induction/exercises/02-ex2-length-of-map/LengthMap.lean`. The math variant of this item is `08-02-ex2m`; do either.

Done when: `./prove check 08-02-ex2` prints "goal met: pass".
