---
id: 23-02-st
tier: read-state
minutes: 6
lesson: 23-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Spurious or real

A teammate tried `bv_decide` three times on two midpoint helpers: `midNaive` (add, then halve) and `midSafe` (`lo + (hi - lo) / 2`). Two attempts printed a counterexample. They now say both helpers are broken. Read the attempts, `chapters/23-bits/demos/ThreeAttempts.lean`: each message is pinned in the comment above its theorem (`#guard_msgs` checks that the comment is exactly what Lean prints there). Compare each attempt's tactic lines with its message.

1. In `ANSWERS.toml`, next to this README, answer the two questions: which attempt's counterexample is potentially spurious (the theorem's name, for example `attempt_x`, without backticks), and which expression `bv_decide` treated as an unknown value in it (copied as the message prints it, without backticks).
2. In `SpuriousPair.lean`, check the reported pair against the real definition: prove that at that pair the real `midSafe` lies between `lo` and `hi`. Before you prove it, compute `midSafe` of the pair on paper, or with `#eval` in a scratch file.

Repo path: `chapters/23-bits/exercises/02-st-spurious-or-real/`

Done when: `./prove check 23-02-st` prints "goal met: pass".
