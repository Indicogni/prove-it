---
id: 34-03-st
tier: read-state
minutes: 6
lesson: 34-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The wrong holes

A teammate proved the lesson's five numbers and four remainders with the pigeonhole lemma. They chose the holes `Finset.range 5`, "one hole per number", closed the maps-to goal, and got stuck on the size goal, where they left a `sorry`. They suspect the rewrite broke it. Read the attempt, `math/chapters/34-combinatorics/demos/WrongHolesAttempt.lean`:

```sh
./prove goals math/chapters/34-combinatorics/demos/WrongHolesAttempt.lean
```

Or open it in the editor and put the cursor at the end of each tactic line in turn. Read the size goal (`case hc`) after each line.

1. In `ANSWERS.toml`, next to this README, answer the two questions: the tactic line after which the size goal could no longer be proved (copy the tactic, without the comment after it), and how many holes the right `t` has for the teammate's statement (a number in digits).
2. Prove `two_share_mod_six` in `SevenNumbers.lean`: seven numbers, remainders mod 6. The statement is locked; the holes are yours to choose.

Repo path: `math/chapters/34-combinatorics/exercises/03-st-the-wrong-holes/`

Done when: `./prove check 34-03-st` prints "goal met: pass".
