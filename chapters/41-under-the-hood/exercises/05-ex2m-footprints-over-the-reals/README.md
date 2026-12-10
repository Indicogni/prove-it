---
id: 41-05-ex2m
tier: core
minutes: 10
lesson: 41-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Footprints over the reals

A theorem's **footprint** is the list of axioms its proof rests on, as `#print axioms` or `./prove axioms` prints it. Lesson 41-03 sorts footprints into categories (41-05 revisits them); this item uses three of them:

- `none`: no axiom at all;
- `constructive`: one or both of `propext` and `Quot.sound`, and nothing else;
- `classical`: `Classical.choice` is in the list (with the other two standard names or without them).

`math/chapters/41-under-the-hood/examples/RealFacts.lean` proves five small facts the way Mathlib users usually prove them:

1. `prime_seven`: 7 is prime, by `norm_num`.
2. `nat_add_comm`: `a + b = b + a` for natural numbers, by the core lemma `Nat.add_comm`.
3. `int_add_comm`: the same for integers, by Mathlib's general lemma `add_comm`.
4. `real_add_comm`: the same for real numbers, by the same general lemma.
5. `card_three`: the finite set `{1, 2, 3}` has three elements, by `decide`.

First, without running anything, write down your prediction for each one. Then run, from the repository root:

```sh
./prove axioms math/chapters/41-under-the-hood/examples/RealFacts.lean
```

The first run of a Mathlib file takes a while (the math package must be set up: `cd math && lake exe cache get`, once). Write each footprint's category in `ANSWERS.toml`, next to this README, as `none`, `constructive` or `classical`, under the theorem's name. Compare with your predictions: which ones surprised you, and what in each proof could explain it?

There is no Lean to write: the item is graded on every Mastery path through 41-05, including one that never introduces Mathlib's tactics.

The file is `chapters/41-under-the-hood/exercises/05-ex2m-footprints-over-the-reals/ANSWERS.toml`.

Done when: `./prove check 41-05-ex2m` prints "goal met".
