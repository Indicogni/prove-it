---
id: 10-02-st
tier: read-state
minutes: 8
lesson: 10-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The two squares

`chapters/10-automation/demos/OmegaProduct.lean` asks `omega` to prove that `x ≤ y` gives `x * x ≤ y * y` for natural numbers. The claim is true, and `omega` fails. Print its report:

```sh
./prove check chapters/10-automation/demos/OmegaProduct.lean
```

Read the report line by line, as lesson 10-02 reads it, then write four answers in `ANSWERS.toml`. Copy symbols from the report where you can; `>=` is accepted for `≥`.

1. `atom_x_times_x`: which letter in the `where` lines stands for the product `x * x`?
2. `hypothesis_line`: which constraint line is the hypothesis `x ≤ y`, written with the letters?
3. `negated_goal_line`: which constraint line says the goal is false, that `x * x` is greater than `y * y`?
4. `why_fails`: why did `omega` fail? Write one letter from the list below.

The reasons for question 4:

- A: the claim is false for some `x ≤ y`, and the report shows the values.
- B: `omega` treats each product as an unknown number with no link to `x` and `y`, and with that picture it cannot rule out values that break the goal.
- C: `omega` cannot use hypotheses, so it never saw `x ≤ y`.

Repo path: `chapters/10-automation/exercises/02-st-the-two-squares/ANSWERS.toml`

Done when: `./prove check 10-02-st` prints "goal met: every answer matches the protected answers".
