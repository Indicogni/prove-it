---
id: 45-05-st
tier: read-state
minutes: 6
lesson: 45-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Read the magma states

`comm_not_assoc` in `chapters/45-proofs-in-an-ai-world/examples/MagmaLaws.lean` refutes "commutativity implies associativity" with one magma, `nand` on `Bool`. Step through it in the editor, or print every anchored state:

```sh
./prove goals chapters/45-proofs-in-an-ai-world/examples/MagmaLaws.lean --anchors
```

1. In `ANSWERS.toml`, next to this README, answer the three questions about those states: the first anchor after which `decide` can close (prove) the goal, the number of goals after `n2`, and the type of the hypothesis that `n2` adds.
2. In `MagmaStateReading.lean`, prove `nand_not_assoc` (GAP `g1`): `nand` is not associative. This is the claim that `demos/NandRefutes.lean` got wrong, negated. The statement is locked.

Repo path: `chapters/45-proofs-in-an-ai-world/exercises/05-st-read-the-magma-states/`

Done when: `./prove check 45-05-st` prints "goal met: pass".
