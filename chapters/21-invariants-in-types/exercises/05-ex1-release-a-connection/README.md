---
id: 21-05-ex1
tier: warm-up
minutes: 5
lesson: 21-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Release a connection

The edge service's database pool keeps its rule, "at most `cap` connections in use", inside its type: every `Pool cap` carries the proof `fits`. Beside the type, releasing a connection is one line on plain numbers, `release inUse = inUse - 1`, and a separate theorem says the result fits. Inside the type, the operation itself owes that proof.

1. Write `Pool.release` in the GAP `s1`: a pool with one connection fewer in use (`p.inUse - 1`), built with `⟨…, …⟩`, whose second part proves that the new count is at most `cap`. Bring the old pool's proof into the context with `have`, then let `omega` do the arithmetic.
2. Prove `kills_three`, `kills_zero`, `kills_seven` and `kills_one`: four closed evaluations of your definition, two of them in a pool of ten. Both sides compute to the same pool, and proof fields never make two pools differ.

File: `chapters/21-invariants-in-types/exercises/05-ex1-release-a-connection/ReleaseInside.lean`

Done when: `./prove check 21-05-ex1` prints "goal met: pass".
