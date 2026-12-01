---
id: 10-04-ex2
tier: core
minutes: 8
lesson: 10-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Shrink the suggestion

The retry policy clamps every delay into the range from `minMs` to `maxMs`, and `nextBackoffMs` computes the next delay: double the previous one, add 10 ms, clamp. A teammate proved the clamp's upper bound by pasting the first call `try?` printed, `grind [= clampBackoffMs]`, and moved on. Your statement is the lower bound of the next delay.

1. Read `clampBackoffMs_le_max`. Which part of its call names the clamp's definition, and which part has the course not taught?
2. Paste the teammate's call into the GAP of `nextBackoffMs_ge_min` and read what `grind` reports. Which function does its assignment give a value to?
3. Replace it with `try?` and read the list. Keep the smallest call that closes the goal and names what the proof needs, and delete `try?`: `try?` itself is turned off in this check.

"Smallest" is a judgement the checker cannot make: any call it accepts passes, including one with a modifier or an invented name. The hints for this item give the reasons a reviewer would ask for.

Repo path: `chapters/10-automation/exercises/04-ex2-shrink-the-suggestion/ShrinkClamp.lean`

Done when: `./prove check 10-04-ex2` prints "goal met: pass".
