---
id: 32-01-st
tier: read-state
minutes: 6
lesson: 32-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The captured name

A teammate wrote `below n`, "the numbers under `n`", and set out to prove that 3 is in `below 5`. After two steps they were stuck. Their attempt is `math/chapters/32-sets-and-functions/demos/BelowAttempt.lean`.

Two facts about names come first; `demos/CapturedName.lean` shows both. A name written inside the braces, as in `{n | …}`, is a new variable that belongs to the braces alone, and it hides any `n` from outside: in `{n | n < n}` every `n` after the bar is the bound one, so the parameter `n` is never used, and Lean accepts the definition with only a warning that the parameter is not referenced. And when a tactic introduces a name that is already taken, the Infoview shows the older variable as `n✝` (lesson 06-02): it is still there, but you can no longer refer to it by name.

Read the attempt's states: in your editor, put the cursor at the end of the `unfold below` line, then at the end of the `rw` line, and watch the Infoview. From the terminal, `./prove goals <file>:<line>`, with the line number your editor shows, prints the goal before and after the step on that line.

Look at the editor's warnings on the file as well. Before you look, predict each answer from lesson 32-01 and lesson 06-02. Then write in `ANSWERS.toml`, between the quotes:

1. `members_below`: which numbers are in the teammate's `below 5`? Write `none`, or list them separated by commas.
2. `goal_b2`: the goal after the `rw` line (anchor `b2`), the text after the turnstile, exactly as Lean prints it.

Then open `BelowFixed.lean`. Its `below` names the element `m`, so the parameter `n` is the bound. Prove the teammate's statement, `three_below_five`, and the inclusion `below_mono`. `decide`, `trivial` (which falls back on `decide`), `simp`, `simp_all`, `aesop`, `exact?`, `apply?` and `hint` are turned off here, so that you read each membership yourself.

Files: `math/chapters/32-sets-and-functions/exercises/01-st-the-captured-name/BelowFixed.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 32-01-st` prints "goal met: pass".
