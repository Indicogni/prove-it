---
id: 35-02-st
tier: read-state
minutes: 6
lesson: 35-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Over budget

A teammate proves the sum law and asks each sequence for the whole tolerance `ε`, not for `ε / 2`. Every line is accepted, and the proof stops at a `sorry`. Their attempt is `math/chapters/35-limits/demos/OverBudget.lean`; read it, do not change it. Each tactic line ends with a label such as `-- @at o2`: that label is the line's **anchor**, the name the course uses for that step.

Open the file in your editor and put the cursor at the end of each anchored line in turn. In the terminal, `./prove goals <file>@<anchor>` prints the state before and after one anchored step, and `--anchors` prints every one of them; the state after the last anchor, `o10`, is the state the proof stops in at the `sorry`:

```sh
./prove goals math/chapters/35-limits/demos/OverBudget.lean@o5
./prove goals math/chapters/35-limits/demos/OverBudget.lean --anchors
```

Read the context at the `sorry`: what do `h₁` and `h₂` promise, and what does the goal ask? Then answer three questions in `ANSWERS.toml`, next to this README, between the quotes:

1. `too_much`: two steps ask a sequence for a tolerance. Write the anchor of the first one, for example `o7`.
2. `goal_at_sorry`: the goal at the `sorry`, after the turnstile `⊢`, exactly as Lean prints it.
3. `example_size`: take `ε = 1`, and an index `n` at which `a n - A = 0.9` and `b n - B = 0.9`. Both `h₁` and `h₂` hold there. What number is the left side of the goal at that index? Write it as a decimal, such as `0.3`.

The file is `math/chapters/35-limits/exercises/02-st-over-budget/ANSWERS.toml`. There is no Lean to write.

Done when: `./prove check 35-02-st` prints "goal met".
