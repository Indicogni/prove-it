---
id: 09-04-ex2m
tier: core
minutes: 8
lesson: 09-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Halving down to one

`HalveSound.lean` has the Collatz count with a budget and its soundness proof, `collatzFuel_sound`, complete, as a model. Below it is a new walk: `halveFuel` halves `n` until it is below 2, with a budget, and the rules `HalvesTo n k` say that `k` halvings take `n` below 2. The rules state their side conditions as `n < 2` and `2 ≤ n`, where the function tests `n ≤ 1`.

1. Read the model. Where does it use the hypothesis that `split at h` added, and in what form does the rule it applies there want it?
2. Copy the model's shape into GAP `g1`, with `halveFuel` and `HalvesTo` in place of `collatzFuel` and `Reaches`.
3. Change the two places where a side condition no longer matches word for word. Lean tells you which: read the error at each `by assumption` that fails.

The witness `halveFuel_sound_witness` applies your theorem to the run from 12 and must keep passing.

Repo path: `chapters/09-recursion-and-specs/exercises/04-ex2m-halving-down-to-one/HalveSound.lean`

Done when: `./prove check 09-04-ex2m` prints "goal met: pass".
