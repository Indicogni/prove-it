---
id: 44-02-st
tier: read-state
minutes: 6
lesson: 44-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# What `rfl` would say

`chapters/44-writing-tactics/demos/DefEqTable.lean` asks `isDefEq`, `whnf` and `inferType` about terms the lesson did not try: the length of a two-element list, `2 * n` against `n + n`, `n + 1` against `Nat.succ n`, `Both p q` and its negation, and a function built by a program. Open it in the editor, or print its messages with:

```sh
./prove check chapters/44-writing-tactics/demos/DefEqTable.lean
```

Each answer is pinned in the docstring above its `#eval`. Before you read one, predict it.

1. In `ANSWERS.toml`, next to this README, answer the four questions: whether `rfl` proves `[1, 2].length = 2` (yes or no); what `isDefEq` answers for `2 * n` and `n + n` (true or false); the result of `whnf` on `¬Both p q`, as the file prints it; and the type `inferType` gives for `fun n => n + 1`.
2. Prove `twice_eq_sum` in `TwiceIsSum.lean`. The table tells you whether `rfl` is a proof; if it is not, use the tactic from lesson 07-05 that proves linear facts about natural numbers.

Repo path: `chapters/44-writing-tactics/exercises/02-st-what-rfl-would-say/`

Done when: `./prove check 44-02-st` prints "goal met: pass".
