---
id: 32-03-st
tier: read-state
minutes: 6
lesson: 32-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Squares collide

A teammate wants to prove that squaring is injective on the integers: if `a * a = b * b`, then `a = b`. They unfolded the definition, tidied the hypothesis and got stuck. The attempt is `math/chapters/32-sets-and-functions/demos/SquareInjAttempt.lean`. Read its proof state after the line `simp only at h`.

In your editor, put the cursor at the end of the `simp only at h` line. From the terminal, `./prove goals <file>:<line>`, with the line number your editor shows, prints the goal before and after the step on that line. Then answer two questions in `ANSWERS.toml`, each between the quotes:

1. `statement_true`: is the teammate's statement true? Answer `yes` or `no`.
2. `other_input`: in that state, let `a` be `3`. Which integer `b` makes the hypothesis `h` true and the goal false? Write the number.

Then prove `square_not_injective` in `SquaresCollide.lean`. The statement is locked. A proof of `Function.Injective` is a function: give it a proof that two inputs have equal squares, and it returns a proof that the inputs are equal.

Repo path: `math/chapters/32-sets-and-functions/exercises/03-st-squares-collide/`

Done when: `./prove check 32-03-st` prints "goal met: pass".
