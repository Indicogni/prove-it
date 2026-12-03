---
id: 33-01-st
tier: read-state
minutes: 6
lesson: 33-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The wrong witness

A teammate wants to show that if `a` divides `b`, then `a` divides `b + a`. They took the hypothesis apart with `obtain`, gave `use` the witness they already had, rewrote with the equation, and got stuck. Their attempt is `math/chapters/33-number-theory/demos/WrongWitnessAttempt.lean`. Read its states: in your editor, put the cursor at the end of each line that ends `-- @at …` and watch the Infoview, or run

```sh
./prove goals math/chapters/33-number-theory/demos/WrongWitnessAttempt.lean
```

Add `:<line>` to the file name, with the number of the line you want, to print the state before and after the tactic on that line.

`use` is a CHOICE: it commits to one witness, and a wrong one can leave a goal that no tactic can finish. Before you look, predict where that happened. Then write in `ANSWERS.toml`, between the quotes:

1. `dead_step`: the anchor of the step after which no tactic could finish the proof (`a1`, `a2` or `a3`).
2. `right_witness`: the witness that works, written with the `c` that `obtain` named, in Lean notation.

Then open `WitnessFix.lean`. Its first line, the teammate's `obtain`, is supplied. Finish the proof inside the GAP with your witness. `exact?`, `apply?`, `hint` and `aesop` are turned off here: each could find a library lemma in place of the witness. So are `simp`, `simp only`, `simp_all` and `norm_num`, which can close the goal after `obtain` without a witness being named.

Files: `math/chapters/33-number-theory/exercises/01-st-the-wrong-witness/WitnessFix.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 33-01-st` prints "goal met: pass".
