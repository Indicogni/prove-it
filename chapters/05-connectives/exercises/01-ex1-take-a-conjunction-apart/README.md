---
id: 05-01-ex1
tier: warm-up
minutes: 5
lesson: 05-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Take a conjunction apart

The file starts with a worked proof, `and_swap`: it takes a pair apart with `obtain` and builds a new pair. Read it, then finish `and_pick`, which does the same with a conjunction of three parts. The hypothesis `p ∧ q ∧ r` is already taken apart for you into `hp : p` and `hr : r` (the middle part is thrown away with `_`). Fill the one GAP: build the pair the goal `r ∧ p` asks for. `trivial` is turned off for this item, so that the step it would hide is yours.

Repo path: `chapters/05-connectives/exercises/01-ex1-take-a-conjunction-apart/AndPick.lean`

Done when: `./prove check 05-01-ex1` prints "goal met: pass".
