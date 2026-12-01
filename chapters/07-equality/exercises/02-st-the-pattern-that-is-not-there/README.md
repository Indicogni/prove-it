---
id: 07-02-st
tier: read-state
minutes: 6
lesson: 07-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The pattern that is not there

A teammate proves that `d` divides `b` when `b = 1 * a` and `a = d * k`. Their proof names the witness `k` and then rewrites with a list of three rules. Every rule in the list is a true equation, and Lean still stops.

Read their attempt, `chapters/07-equality/demos/WrongRuleInList.lean`. Put the cursor after each rule in the list and watch the goal, or print the states on the line of the rule list with:

```sh
./prove goals chapters/07-equality/demos/WrongRuleInList.lean:25
```

1. In `ANSWERS.toml` in this folder, write the name of the rule Lean failed to use, exactly as it appears in the teammate's list. In `chapters/07-equality/NOTES.md` (written by `./prove notes 07`), under 07-02, write the goal right before that rule and why the rule's pattern is not in it.
2. Prove the statement in `PatternNotThere.lean`. The teammate's first line, `exists k`, is supplied; write the rewrite list that works.

Done when: `./prove check 07-02-st` prints "goal met: pass".
