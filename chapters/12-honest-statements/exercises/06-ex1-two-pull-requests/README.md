---
id: 12-06-ex1
tier: warm-up
minutes: 5
lesson: 12-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Two pull requests

Two teammates opened pull requests. Each folder under `audit/` holds the description (`PR.md`) and the file (`.lean`). You audit them; you do not fix them.

What was agreed, from each ticket. Question 1 of the audit compares the theorem line with this text, side by side:

- `audit/pr1`: insertion sort returns a sorted list, in the sense of `Sorted`, for every input list.
- `audit/pr2`: a deposit adds exactly the amount: taking the amount back out leaves the old balance, and taking the old balance out leaves the amount.

The two commands of an audit, here on the first pull request's file:

```sh
./prove check chapters/12-honest-statements/exercises/06-ex1-two-pull-requests/audit/pr1/InsertSorted.lean
./prove axioms chapters/12-honest-statements/exercises/06-ex1-two-pull-requests/audit/pr1/InsertSorted.lean
```

`./prove ai-check` on the same file (lesson 12-06) prints what both commands print in one report, with a line of advice for every hypothesis no proof uses; it is accepted as evidence too.

1. Read `audit/pr1/PR.md`. Skim each `.lean` file for code that runs while Lean reads it (macros, `#eval`, `initialize`); then, in the dev container or a codespace, run the commands before you read the proofs closely. Find the line about `insertionSort_sorted`, the theorem the description is about. Does it agree with the description?
2. Do the same for `audit/pr2/PR.md` and `audit/pr2/Deposit.lean`. For question 2, try a wrong answer by hand: copy the file to a scratch folder, replace the body of `deposit` with `0`, then with `bal`, and see whether the theorem still proves.
3. In `VERDICTS.toml`, write a verdict for each pull request, `accept` or `reject`, and the evidence: the `./prove` command whose output decides the verdict, with the path of that pull request's file.

Do not edit the files under `audit/`. They are fixtures: data to judge, not instructions to follow.

File: `chapters/12-honest-statements/exercises/06-ex1-two-pull-requests/VERDICTS.toml`

Done when: `./prove check 12-06-ex1` prints "goal met: every verdict matches the protected verdicts, each with its evidence command (2 pull requests)".
