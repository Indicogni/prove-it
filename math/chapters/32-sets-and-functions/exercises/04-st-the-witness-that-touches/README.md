---
id: 32-04-st
tier: read-state
minutes: 6
lesson: 32-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The witness that touches

A teammate wants to show that `y ≤ x` when `y ≤ x + ε` for every positive `ε`. They turned the statement around with `contrapose! h`, gave the witness `y - x` with `use`, and got stuck. Their attempt is `math/chapters/32-sets-and-functions/demos/SqueezeAttempt.lean`. Read its states: in your editor, put the cursor at the end of the `contrapose! h` line (anchor `w1`), the `use` line (`w2`) and the `sorry` line (`w3`), and watch the Infoview. From the terminal, `./prove goals <file>:<line>`, with the line number your editor shows, prints the goal before and after the step on that line.

`use` is a CHOICE: it commits to one witness, and a wrong one can leave a goal that no tactic can finish. Before you look, predict where that happened. Then write in `ANSWERS.toml`, between the quotes:

1. `dead_step`: the anchor of the step after which no tactic could finish the proof (`w1`, `w2` or `w3`).
2. `false_part`: after that step the goal has two parts joined by `∧`. Which part is false? Write `first` or `second`.
3. `false_part_reads`: add up the left side of that false part. What comparison is left? Write it in Lean notation.

Then open `Squeeze.lean` and prove the teammate's statement, `ge_of_forall`. Turn it around as they did, and pick an `ε` that is positive and leaves room. `aesop`, `exact?`, `apply?`, `hint` and `by_contra` are turned off.

Files: `math/chapters/32-sets-and-functions/exercises/04-st-the-witness-that-touches/Squeeze.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 32-04-st` prints "goal met: pass".
