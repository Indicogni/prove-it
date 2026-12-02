---
id: 31-03-st
tier: read-state
minutes: 7
lesson: 31-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# What linarith assumed

`math/chapters/31-numbers-and-casts/demos/MidpointWrongTool.lean` states one claim twice, "the midpoint is at least the lower end", once over the natural numbers and once over the real numbers, and gives each the other's tool: `linarith` on the natural numbers, `omega` on the real numbers. Both claims are true, and both tools fail. Print the report:

```sh
./prove check math/chapters/31-numbers-and-casts/demos/MidpointWrongTool.lean
```

Read both messages, as lesson 31-03 reads `linarith`'s report, then write four answers in `ANSWERS.toml`, between the quotes. Copy text from the report where a question asks for it.

1. `negated_goal`: under the first error, `linarith` prints the hypotheses it worked with. One of them is not in the statement of `lo_le_mid_nat`. Copy that line.
2. `omega_reason`: the second error is `omega`'s. Copy the first sentence of its explanation, the line after "omega could not prove the goal:", up to its first full stop.
3. `why_linarith`: why did `linarith` fail on the natural-number midpoint? Write one letter from the first list below.
4. `why_omega`: why did `omega` fail on the real-number midpoint? Write one letter from the second list below.

The reasons for question 3:

- A: the claim is false on the natural numbers, because `/` rounds the midpoint down below `lo`.
- B: `linarith`, like `ring`, reads no hypothesis, so it never saw `h : lo ≤ hi` and had nothing to add up.
- C: `linarith` cannot express how `/` rounds on ℕ, so `(lo + hi) / 2` is an unknown to it, unlinked to `lo` and `hi`.

The reasons for question 4:

- A: `omega` treated the real numbers as integers, and over the integers `(lo + hi) / 2` rounds, so it could not finish.
- B: `omega` works only with facts about natural numbers and integers, and every fact here is about real numbers.
- C: the claim is linear, and `omega` decides linear arithmetic, so the failure means the claim is false over ℝ.

Repo path: `math/chapters/31-numbers-and-casts/exercises/03-st-what-linarith-assumed/ANSWERS.toml`

Done when: `./prove check 31-03-st` prints "goal met: every answer matches the protected answers".
