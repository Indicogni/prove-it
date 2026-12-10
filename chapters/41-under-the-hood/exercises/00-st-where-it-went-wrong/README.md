---
id: 41-00-st
tier: read-state
minutes: 6
lesson: 41-00
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Where it went wrong

Modulo 5, the class of 2 is the class of 7. A teammate reasoned that two classes are equal when the numbers are, wrote `suffices h : (2 : Nat) = 7 by rw [h]`, and finished with `decide`, which failed. They now suspect the classes differ. Read the attempt, `chapters/41-under-the-hood/demos/SufficesTooStrong.lean`, one step at a time:

```sh
./prove goals chapters/41-under-the-hood/demos/SufficesTooStrong.lean
```

Or open it in the editor and put the cursor at the end of each tactic line in turn. For each step, ask: is the goal still true?

1. In `ANSWERS.toml`, next to this README, write `unprovable_at`: the line number of the tactic after which the goal could no longer be proved, as the editor and `./prove goals` number the lines (digits only).
2. Write `classes_equal`: are the class of 2 and the class of 7, modulo 5, equal? Write `yes` or `no`, in lower case.
3. Write `first_move`: the library theorem the first step should have applied, by its full name.
4. Prove `two_eq_seven` in `TwoSevenFix.lean`. The statement is locked; the moves are yours.

Files: `chapters/41-under-the-hood/exercises/00-st-where-it-went-wrong/TwoSevenFix.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 41-00-st` prints "goal met: pass".
