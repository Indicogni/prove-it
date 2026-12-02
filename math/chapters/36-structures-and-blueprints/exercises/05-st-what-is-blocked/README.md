---
id: 36-05-st
tier: read-state
minutes: 7
lesson: 36-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# What is blocked

`math/chapters/36-structures-and-blueprints/examples/PrimeCyclicLeaves.lean` is the second stage of the lesson's blueprint for "a group of prime size is cyclic". Read its declaration graph from the repository root:

```sh
./prove deps math/chapters/36-structures-and-blueprints/examples/PrimeCyclicLeaves.lean
```

The paper proof's edges, which `./prove deps` cannot show for a node whose proof is still `sorry` (a `sorry` cites nothing):

- sentence 4, `card_zpowers_eq`, uses sentences 2 and 3, `card_zpowers_dvd` and `card_zpowers_ne_one`;
- sentence 5, `zpowers_eq_top`, uses sentence 4;
- the main theorem, `isCyclic_of_card_prime`, uses sentence 1, `exists_ne_one`, and sentence 5.

Answer three questions in `ANSWERS.toml`, in this folder, between the quotes. Write a declaration's name as `./prove deps` prints it.

1. `sorry_node`: one declaration whose own proof is `sorry`.
2. `blocked_node`: one declaration that is blocked: no `sorry` of its own, but it uses one that has.
3. `prove_next`: the declaration to prove next: a `sorry` node whose uses, in the list above, are all proved.

File: `math/chapters/36-structures-and-blueprints/exercises/05-st-what-is-blocked/ANSWERS.toml`

Done when: `./prove check 36-05-st` prints "goal met: every answer matches the protected answers".
