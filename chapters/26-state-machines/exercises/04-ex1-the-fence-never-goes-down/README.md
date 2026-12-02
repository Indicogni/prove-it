---
id: 26-04-ex1
tier: warm-up
minutes: 5
lesson: 26-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The fence never goes down

The fenced storage of lesson 26-04 keeps a fence: the token of the newest write it accepted. "The fence never goes down" is a property of two moments, a state and the state one step later. State and statement are supplied; the proof is yours.

1. Prove `fence_monotone`: whatever event happens, one step of `Step` never lowers the fence. The step `ha` was built by one of two rules; take it apart with `cases ha with`, and in each alternative name only the arguments the goal does not already fix (lesson 26-01).
2. In each case, restate the goal with `show` before you close it, so that you see the post-state's fence written out: `{ s with … }.fence` is only a projection to `omega` until you do.
3. `fence_monotone_witness` is supplied: it applies your theorem to a real accept step and must keep passing.

File: `chapters/26-state-machines/exercises/04-ex1-the-fence-never-goes-down/FenceMonotone.lean`

Done when: `./prove check 26-04-ex1` prints "goal met: pass".
