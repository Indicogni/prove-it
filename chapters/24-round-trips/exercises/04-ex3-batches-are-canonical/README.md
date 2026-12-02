---
id: 24-04-ex3
tier: stretch
minutes: 15
lesson: 24-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Batches are canonical

`decodeN n` reads `n` frames one after another and returns their payloads and the bytes after the last one; `encodeAll` writes frames back to back. Lesson 24-02 proved that reading back what `encodeAll` wrote works. Prove the other half: whatever `decodeN n` accepts was written by `encodeAll`, followed by the rest.

1. In GAP `g1`, prove `decodeN_canonical`. `decodeFrame_canonical`, canonicity of one frame, is supplied and proved.
2. The step reads one frame and then `n` more, from a different input and into a different list of payloads. Decide which variables the induction hypothesis must leave free (24-03).
3. Run `./prove check 24-04-ex3`.

This Stretch leaves every tactic of the chapters so far open, `fun_induction`, `grind` and `simp_all` included: choosing the generalization by hand is still the clearest route, but here you may let a tool try.

File: `chapters/24-round-trips/exercises/04-ex3-batches-are-canonical/BatchCanonical.lean`

Done when: `./prove check 24-04-ex3` prints "goal met: pass".
