---
id: 10-03-ex2
tier: core
minutes: 8
lesson: 10-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The next delay

The retry policy computes its next delay from the previous one: double it, add 10 ms, and clamp the result with `clampBackoffMs`. That is `nextBackoffMs`. The file proves the bounds of the clamp for you, by cases and `omega`. You prove a changed statement: the next delay is never shorter than the previous one, as long as the previous one is within the maximum.

1. Read `clampBackoffMs`, `nextBackoffMs` and the worked theorem `clampBackoffMs_in_bounds`. Does the worked theorem give you the new statement on its own? It bounds the clamp by `minMs` and `maxMs`; the new statement compares the next delay with `prevMs`.
2. In GAP `g1`, prove `nextBackoffMs_ge_prev` with `grind`. The check requires `grind` in your proof. Ask what `grind` must be told: `nextBackoffMs` is defined in terms of a second function.
3. If `grind` fails, find the line of its report that gives a value to a function call, and decide which definition `grind` was missing.
4. The `helpers` region is optional. You may leave it empty.

The witness `nextBackoffMs_ge_prev_witness` applies your theorem to a previous delay of 100 ms in the range from 50 to 1000 ms; it is supplied.

File: `chapters/10-automation/exercises/03-ex2-the-next-delay/NextBackoff.lean`

Done when: `./prove check 10-03-ex2` prints "goal met: pass".
