<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Memo

The memo is the write-up a reviewer reads first. Keep it short: a sentence or two per heading, and a command wherever a command is the evidence. The `RUBRIC.md` skills this file shows: **evidence**, **acceptance**, **reading-goals** and **search**.

## What I proved

One paragraph: the engine's rules, the optimizer's equivalence, safety of the gateway and what `revoked_denied` means for a call, and your two statements, in English, and the command whose output shows they pass.

## The evidence table, for this capstone

The rows are the course's evidence table (lesson 12-05), every row of it, with `ai-check` added at the end. Fill in each row in this capstone's terms. For a method you did not use, say what it would have covered and what it would have cost.

| Method | What it covers here | What it leaves |
|---|---|---|
| `#eval` / `#guard` tests on the team's pack | | |
| `decide` | | |
| `native_decide` (graded work refuses it) | | |
| `bv_decide` (not used here: say what it would cover) | | |
| a kernel-checked theorem | | |
| an inductive invariant (`Inv`, for every reachable state) | | |
| mutation / kills | | |
| differential testing against a Lean model | | |
| `lake comparator` (not run here: say what it would cover) | | |
| `./prove ai-check --against` | | |

## The hand-off

- **Verdict:** accept / reject.
- **Evidence:** the `./prove` command, and the line of its output that decides it.
- **The run against the draft:** what it printed, and why that was not enough.
- **Tag:** the taxonomy tag that names the flaw the reply exposed, and why that tag and not a more general one.
- **The request it gets wrong:** the request from `agentSlice_flips`, in words, and which policy the agent's slice lost.

## My contract: what it caught, and what it could not

- **What the draft caught:** which wrong slices its two statements reject.
- **What the draft let through:** the agent's slice, and one more.
- **What my contract adds:** the statements you added, and the wrong slices each one rejects.
- **What my contract still could not catch:** one slice an agent could hand back that meets every statement of your contract and is still not what the team wants. Then the statement you would add, or why no statement about decisions can say it.

## Hints I opened

Name the hints you opened, for example "engine hint 2; optimizer hint 3", or write "none". Hint 3 or 4 means "passed with help".

## What I learned from Lean

- One step where you were stuck: what the goal was, what the Infoview or the error said, and what you changed.
- The library facts you used, how you found or checked each one, and why you needed no others.
