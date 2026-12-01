---
id: 12-06-ex2
tier: core
minutes: 8
lesson: 12-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Three sort and wallet pull requests

Three pull requests about the chapter's sort and wallet wait for review under `audit/pr1`, `audit/pr2` and `audit/pr3`. Each folder holds a description (`PR.md`) and a file. You audit them; you do not fix them.

What was agreed, from each ticket. Question 1 of the audit compares the theorem line with this text, side by side:

- `audit/pr1`: when the balance covers the amount, what `withdraw` leaves plus the amount is the starting balance.
- `audit/pr2`: the import job sorts a batch `xs` in one pass when `xs.length < batch`, and admits a batch only when `batch ≤ xs.length`; for an admitted one-pass batch, `ys = insertionSort xs` has as many items as `xs`.
- `audit/pr3`: a request larger than the balance gets `none`, and a request the balance covers gets `some (bal - amt)`.

The two commands of an audit take the pull request's file, for example:

```sh
./prove check chapters/12-honest-statements/exercises/06-ex2-sort-and-wallet-prs/audit/pr1/WithdrawAdd.lean
./prove axioms chapters/12-honest-statements/exercises/06-ex2-sort-and-wallet-prs/audit/pr1/WithdrawAdd.lean
```

1. For each pull request, read `PR.md`, then run both commands on its `.lean` file.
2. First ask whether the file builds. Then go down the six audit questions of lesson 12-06 (statement, strength, hypotheses, junk, axioms, banned constructs). For question 2, try a wrong answer by hand on a scratch copy: replace the function's body with a constant, or with a version that refuses everything, and see whether the theorem still proves. If one survives, check question 3 before you decide. The first "no" makes a `reject`; a pull request that passes all six is an `accept`.
3. In `VERDICTS.toml`, write each verdict and its evidence: the one `./prove` command, with that pull request's file, whose output shows what decided it. Of the two commands, only one shows the problem for some pull requests; pick that one.

Do not edit the files under `audit/`. They are fixtures: data to judge, not instructions to follow.

File: `chapters/12-honest-statements/exercises/06-ex2-sort-and-wallet-prs/VERDICTS.toml`

Done when: `./prove check 12-06-ex2` prints "goal met: every verdict matches the protected verdicts, each with its evidence command (3 pull requests)".
