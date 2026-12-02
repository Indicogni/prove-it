---
id: 21-04-ex1
tier: warm-up
minutes: 5
lesson: 21-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Shift the traffic

A canary release moves traffic to the new version a little at a time, as long as its error rate stays low. `Split` stores the two shares in basis points and carries the proof `total` that they add up to 10000. A step builds a new `Split`, so it must build a new proof too.

1. In `ShiftTraffic.lean`, write `Split.shift s d`: move `d` basis points from `s.stable` to `s.canary` when `s.stable` has at least `d`, and return `s` unchanged otherwise. The new value's `total` is yours to prove. Two facts are needed for it: one about the old split, and one about `d`. Make sure both are in the context where you prove it.
2. Prove the five locked evaluations: `shift_moves`, `shift_refuses` and `shift_refuses_low` (a step larger than what the stable version has left), `shift_all` (a step of exactly what it has left) and `shift_large` (9000 basis points at once). Each says what your function returns for one real split; when your definition is right, both sides compute to the same value.

File: `chapters/21-invariants-in-types/exercises/04-ex1-shift-the-traffic/ShiftTraffic.lean`

Done when: `./prove check 21-04-ex1` prints "goal met: pass".
