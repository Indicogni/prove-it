<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Memo

The memo is the write-up a reviewer reads first. Keep it short: a sentence or two per heading, and a command wherever a command is the evidence. The `RUBRIC.md` skills this file shows: **evidence**, **acceptance**, **reading-goals** and **search**.

## What I proved, and what I built

One paragraph: the decider's soundness and completeness and what `eval_iff` bridges, in English; what `taut` does with a goal, step by step, and who checks each step; and the command whose output shows the three parts pass.

## One refusal, shown

A goal of your own that is not a tautology, the message your tactic printed for it, and a check by hand that the formula is false in the row it named. Run it in a scratch copy of `Taut.lean`, never in the graded file.

## The evidence table, for this capstone

The rows are every row of the course's evidence table (lesson 12-05), plus three rows for this capstone: the kernel's run of the decider (proof by reflection), `fail_if_success`, and `ai-check`. Three of the course's rows, `bv_decide`, differential testing and `lake comparator`, are in 12-05's fold "Met later in the software branch"; read that fold if you skipped it. Fill in each row in this capstone's terms. For a method you did not use, say what it would have covered and what it would have cost.

| Method | What it covers here | What it leaves |
|---|---|---|
| `#eval` / `#guard` tests of `evalB`, `taut` and `falsifier` on fixed formulas | | |
| `decide` (and `rfl` on the decider's answer) | | |
| `native_decide` (graded work refuses it: say what it would change in a proof by `taut`) | | |
| `bv_decide` (not used here: say what it would cover) | | |
| a kernel-checked theorem (`sound`, `complete`, `eval_iff`) | | |
| proof by reflection: the kernel's run of the decider on one goal | | |
| `fail_if_success` on a goal that is not a tautology | | |
| mutation / kills | | |
| differential testing against a Lean model | | |
| `lake comparator` (not run here: say what it would cover) | | |
| `./prove ai-check --against` | | |

## The hand-off

- **Verdict:** accept / reject.
- **Evidence:** the `./prove` command, and the line of its output that decides it.
- **What the output cannot show:** that line says the reply does not prove a statement of your contract; a correct function written against the draft would lack it too. Say which proof shows that the agent's function is wrong (`agent_lies`), and why the verdict needs both.
- **The run against the draft:** what it printed, and why that was not enough.
- **Tag:** the taxonomy tag that names the gap in the draft contract that let the reply through, and why that tag and not a more general or a nearby one.
- **The reply's own claims:** a claim in `MESSAGE.md` or in the reply's comments that its file does not support, if you found one, and the tag it would earn on its own.
- **The formula it gets wrong:** the formula of `agent_lies`, the row the agent's function reports, and the row it should have reported.
- **What the kernel says about it:** whether a wrong row can make `taut` prove a false statement, and what it can make a user do.

## My contract: what it caught, and what it could not

- **What the draft caught:** which wrong row-finders its two statements reject.
- **What the draft let through:** the agent's function, and one more.
- **What my contract adds:** the statements you added, and the wrong row-finders each one rejects.
- **What my contract still could not catch:** one row-finder an agent could hand back that meets every statement of your contract and is still not what the team wants. Then the statement you would add, or why no statement can say it.

## Hints I opened

Name the hints you opened, for example "decider hint 2; tactic hint 3", or write "none". Hint 3 or 4 means "passed with help".

## What I learned from Lean

- One step where you were stuck: what the goal or the message was, what the Infoview or the error said, and what you changed.
- The library facts and the Lean API functions you used, how you found or checked each one, and which you tried and dropped.
