---
id: 41-01-ex2
tier: core
minutes: 10
lesson: 41-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Tagged values

A log line with its line number, a request with its id, a value with its version: data with a number attached. `Tagged α` holds a number `tag` and a value `val : α`. It is written once, over `α : Sort u`, so `α` may live on any floor: numbers, strings, boxes that hold types, or a proposition, whose values are proofs. The `universe u` line, the structure, `Box` and `natBox` are supplied.

1. Write the body of `Tagged.map`. Its type is fixed: given `f : α → β` and a tagged value, return a tagged value of `β`. Its docstring says what it does: apply `f` to the value and keep the tag.
2. Prove `proof_tag` and `box_tag`: the same `map` used on a proof, one floor down, and on a `Box`, one floor up. Before you prove them, say which floor `α` lives on in each use.
3. In the `helpers` region, state and prove two theorems about `map`: `map_tag`, with explicit arguments `f` then `t`, says that mapping never changes the tag; `map_id`, with explicit argument `t`, says that mapping the function that returns its input gives back the same tagged value. Both must hold on every floor, as `map` does: the hidden checks use your two theorems on every floor, and a statement restricted to one floor fails them.

The grader also checks that your `map` uses only the structure's own pieces (`Tagged.mk`, `tag`, `val`) and the function you are given.

File: `chapters/41-under-the-hood/exercises/01-ex2-tagged-values/TaggedValues.lean`

Done when: `./prove check 41-01-ex2` prints "goal met: pass".
