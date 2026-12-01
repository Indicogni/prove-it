---
id: 10-03-ex1
tier: warm-up
minutes: 5
lesson: 10-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Tell grind the definition

The retry clamp keeps a raw delay between `minMs` and `maxMs`. Its lower bound says the clamped delay is never below `minMs`, provided `minMs ≤ maxMs`.

1. Read the definition of `clampBackoffMs` at the top of the file, and the statement of `clampBackoffMs_ge_min`.
2. Replace the `sorry` in the GAP with one `grind` call. On its own, `grind` treats `clampBackoffMs` as an unknown function; give it what it needs.
3. Run the check. If `grind` fails, read the assignment block at the end of its report, and ask whether the values are a black box or a real counterexample.

The witness below the GAP applies your theorem to a raw delay of 1 ms in the range from 3 to 7 ms; it is supplied and checked for you.

File: `chapters/10-automation/exercises/03-ex1-tell-grind-the-definition/ClampLower.lean`

Done when: `./prove check 10-03-ex1` prints "goal met: pass".
