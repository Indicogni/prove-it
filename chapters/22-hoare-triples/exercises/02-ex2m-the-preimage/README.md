---
id: 22-02-ex2m
tier: core
minutes: 8
lesson: 22-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The preimage

For an assignment `f`, the weakest precondition `wp (Cmd.assign f) Q` is the preimage of Q under `f`. "Weakest" means that every precondition that works is contained in it. You prove that for every assignment, then check it on one triple from number theory.

1. Prove `wp_assign_weakest`: if `Triple P (Cmd.assign f) Q` holds and the state `s` meets P, then `s` meets `wp (Cmd.assign f) Q`. Use the triple's field `holds` on one run of the assignment: choose its budget, its end state and the proof that the run ends there.
2. Finish `wp_assign_weakest_witness`. Its first line is supplied: it applies `wp_assign_weakest` to the odd step of the Collatz map, `x := 3 * x + 1`, with "x is odd" before, "x is even" after, and the start `x = 7`. Prove each hypothesis that remains, one GAP per hypothesis: the triple, for every odd `x`, and the fact that the start meets the precondition. The witness is not about its conclusion, which `decide` could check alone: its point is that the theorem's hypotheses, the precondition and the run, hold for one real input, so the theorem is not true only because they never hold.

File: `chapters/22-hoare-triples/exercises/02-ex2m-the-preimage/Preimage.lean`

Done when: `./prove check 22-02-ex2m` prints "goal met: pass".
