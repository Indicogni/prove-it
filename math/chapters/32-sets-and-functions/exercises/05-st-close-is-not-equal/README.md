---
id: 32-05-st
tier: read-state
minutes: 8
lesson: 32-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Close is not equal

A log tool matches lines from two services when their timestamps are within one second of each other. A teammate wants to group matching lines into buckets, so they set out to prove that "within one second" is an equivalence relation. Two fields went through; the third did not. Their attempt is `math/chapters/32-sets-and-functions/demos/WithinOneAttempt.lean`. Read its states: in your editor, put the cursor at the end of the `intro x y z h₁ h₂` line (anchor `t1`), then at the end of the `unfold WithinOne at *` line below it (`t2`), and watch the Infoview. From the terminal, `./prove goals <file>:<line>`, with the line number your editor shows, prints the goal before and after the step on that line.

Before you look, predict each answer from lesson 32-05. Then write in `ANSWERS.toml`, between the quotes:

1. `failing_field`: which field can no proof finish? Write `refl`, `symm` or `trans`.
2. `counterexample`: the smallest three numbers `x`, `y`, `z`, smallest first and separated by spaces, that satisfy the hypotheses of that field and break its goal.

Then open `CloseIsNotEqual.lean` and prove `withinOne_not_equiv`: the relation is not an equivalence. `aesop`, `simp_all`, `exact?`, `apply?` and `hint` are turned off here.

Files: `math/chapters/32-sets-and-functions/exercises/05-st-close-is-not-equal/CloseIsNotEqual.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 32-05-st` prints "goal met: pass".
