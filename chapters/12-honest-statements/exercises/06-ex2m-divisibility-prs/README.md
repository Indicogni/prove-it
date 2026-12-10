---
id: 12-06-ex2m
tier: core
minutes: 8
lesson: 12-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Three divisibility pull requests

Three pull requests add divisibility facts on `Nat` to a shared file: `audit/pr1`, `audit/pr2` and `audit/pr3`. Each folder holds a description (`PR.md`) and a file. You referee them; you do not fix them. `∣` is read "divides" (typed `\mid`).

What was agreed, from each ticket. Question 1 of the audit compares the theorem line with this text, side by side; with no function to mutate, question 2 is part of that comparison (no extra hypothesis, no weaker conclusion):

- `audit/pr1`: 37 divides 111111.
- `audit/pr2`: for every `a` and every `b`, `a / b * b + a % b = a`.
- `audit/pr3`: 7 divides 14.

The two commands of an audit take the pull request's file, for example:

```sh
./prove check chapters/12-honest-statements/exercises/06-ex2m-divisibility-prs/audit/pr1/BigDivisor.lean
./prove axioms chapters/12-honest-statements/exercises/06-ex2m-divisibility-prs/audit/pr1/BigDivisor.lean
```

`./prove ai-check` on the same file (lesson 12-06) prints what both commands print in one report, with a line of advice for every hypothesis no proof uses; it is accepted as evidence too.

1. For each pull request, read `PR.md`. Skim each `.lean` file for code that runs while Lean reads it (macros, `#eval`, `initialize`); then, in the dev container or a codespace, run the commands before you read the proofs closely.
2. Go down the six audit questions of lesson 12-06 for each one. For the junk question, apply the paper-reading rule of lesson 12-03 when a divisor is 0: work out what the statement says there, what paper says, and whether the result is false, misleading or harmless. The values of `a / 0` and `a % 0` on `Nat` are in the junk-value table of lesson 12-03; or `#eval (7 : Nat) / 0` and `#eval (7 : Nat) % 0` in your editor.
3. In `VERDICTS.toml`, write each verdict, `accept` or `reject`, and its evidence: the `./prove` command, with that pull request's file, whose output shows what decided it.

Do not edit the files under `audit/`. They are fixtures: data to judge, not instructions to follow.

File: `chapters/12-honest-statements/exercises/06-ex2m-divisibility-prs/VERDICTS.toml`

Done when: `./prove check 12-06-ex2m` prints "goal met: every verdict matches the protected verdicts, each with its evidence command (3 pull requests)".
