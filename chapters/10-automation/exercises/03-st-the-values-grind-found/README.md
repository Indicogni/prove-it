---
id: 10-03-st
tier: read-state
minutes: 6
lesson: 10-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The values grind found

Two more `grind` failures are pinned, word for word, in the doc comments of two demo files. Lesson 10-03 did not read these two. Read each report's last block, the assignment, and answer five questions in `ANSWERS.toml`, one answer between the quotes of each table.

- `chapters/10-automation/demos/GrindLowerNoHyp.lean`: `grind [clampBackoffMs]` on the lower bound of the clamp, `minMs ≤ clampBackoffMs rawMs minMs maxMs`, with no hypothesis about `minMs` and `maxMs`.
- `chapters/10-automation/demos/GrindNextBlackBox.lean`: `grind [clampBackoffMs]` on the lower bound of the next delay, `minMs ≤ nextBackoffMs prevMs minMs maxMs`, with the hypothesis `hValid : minMs ≤ maxMs`.

1. `[which_branch]`: in the `GrindLowerNoHyp` report, read the assigned values of `rawMs`, `minMs` and `maxMs`. Which branch of `clampBackoffMs` do they take? A: the first, which returns `minMs`. B: the second, which returns `maxMs`. C: the third, which returns `rawMs`. Answer with one letter.
2. `[real_value]`: what number does the real clamp return at those values? Compare it with the value the report gives to `clampBackoffMs rawMs minMs maxMs`.
3. `[missing_fact]`: the values of question 1 are real inputs that break the bound. Write the hypothesis that rules them out, as a statement in Lean syntax, or by the name it has in `GrindNextBlackBox`.
4. `[blackbox_or_real]`: in the `GrindNextBlackBox` report, compute the real next delay at the assigned inputs and compare it with the value the report gives to `nextBackoffMs prevMs minMs maxMs`. Are the values a real counterexample or a black box? Answer `real` or `black box`.
5. `[not_told]`: which definition was `grind` not told in `GrindNextBlackBox`? Give its name.

File: `chapters/10-automation/exercises/03-st-the-values-grind-found/ANSWERS.toml`

Done when: `./prove check 10-03-st` prints "goal met: every answer matches the protected answers".
