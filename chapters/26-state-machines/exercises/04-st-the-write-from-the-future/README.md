---
id: 26-04-st
tier: read-state
minutes: 6
lesson: 26-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The write from the future

`demos/AcceptedIssued.lean` tries to prove `AcceptedIssued`, "every accepted write carries a token that was issued", by direct induction on `Reachable`. One case fails, and `omega` prints a possible counterexample: a list of constraints on three numbers. Read the attempt:

```sh
./prove check chapters/26-state-machines/demos/AcceptedIssued.lean
./prove goals chapters/26-state-machines/demos/AcceptedIssued.lean:<line>
```

The first command names the line of the `omega` that fails; give the second the line number of the `show` line just before it, and it prints the goals before and after that line.

Or open it in the editor and put the cursor at the end of each tactic line in turn. Match each letter in omega's constraints with the field it stands for.

1. In `ANSWERS.toml`, next to this README, answer the four questions: the rule whose case fails, which letter of omega's constraints stands for the accepted token, how that token compares with `s.issued` in omega's counterexample, and whether a run can reach the concrete state `cti` of `WriteFromFuture.lean`. Each question says the form of its answer.
2. Prove `cti_breaks_step` in `WriteFromFuture.lean`: `cti` satisfies `AcceptedIssued`, one accept step leads from it to `ctiAfter`, and `ctiAfter` breaks it. The statement is locked.

Repo path: `chapters/26-state-machines/exercises/04-st-the-write-from-the-future/`

Done when: `./prove check 26-04-st` prints "goal met: pass".
