<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Memo

The memo is the write-up a reviewer reads first. Keep it short: a sentence or two per heading, and a command wherever a command is the evidence. The `RUBRIC.md` skills this file shows: **evidence**, **acceptance**, **reading-goals** and **search**.

## What I proved

One paragraph: the theorems of `vm`, your `spec` from `fold`, the refinement of `refine`, and the two theorems of `diff`, in English, and the command whose output shows they pass.

## What the differential test found

- **The run:** the command you ran (`echo 1000 | lake env lean --run capstones/stack-vm/diff/DiffTest.lean`, or your own executable) and the two lines it printed.
- **The bug:** your shrunk `bugCase`, and in one sentence what it shows about `runV2`.
- **Is it a bug?** `eval` uses `Int`, which never overflows; `runV2` uses 64-bit integers, as the engine it replaces did. Which one should the shop want, and what would you change: the machine, the language, or the rules the business team may write?

## The evidence table, for this capstone

The rows are the course's evidence table (lesson 12-05), with the methods this capstone added. Fill in each row in this capstone's terms. For a method you did not use, say what it would have covered and what it would have cost; for `native_decide`, what it would have added to the axiom list.

| Method | What it covers here | What it leaves |
|---|---|---|
| `#eval` / `#guard` tests | | |
| the differential test of `diff` (1000 generated cases) | | |
| `decide` (the kills, the two regression theorems) | | |
| `native_decide` (graded work refuses it) | | |
| a kernel-checked theorem (`compile_correct`, `optimize_sound`) | | |
| a refinement (`run_refines`, the square of `refine`) | | |
| mutation (`fold`) | | |
| `./prove ai-check --against` | | |

## The hand-off

- **My contract's two statements**, as written in my `CONTRACT.lean`.
- **Verdict:** accept / reject.
- **Evidence:** the `./prove` command, and the line of its output that decides it.
- **Tag**, and the definition the reply changed.
- **The message's argument:** what the agent said about the measure it chose, whether it is right about the machine, and why that does or does not change the verdict.
- **What `agent_sound` and `agent_grows` say together** about the reply's code.

## The hand-off: what the contract caught, and what it could not

- **What my contract caught:** which part of the reply the statements, the statement lock, the definition check and the axiom check stopped.
- **What it would not have caught:** the result of `ai-check` against a copy of your contract with `optimize_size_le` set back to `True`, and why.
- **What it could not catch:** a `compile` or an `optimize` that meets every statement of your contract and that you would still not merge. Write it down.
- **What I would tighten:** the statement you would add, or why no statement can reject it.

## Hints I opened

`./prove hint capstone-stack-vm-<part> <level>` records the highest level you opened, and `./prove progress` shows it; reading `HINTS.md` directly is recorded by nothing. Name every hint you saw either way, for example "fold hint 2; diff hint 3", or write "none". Hint 3 or 4 means "passed with help", and so does opening `templates/CONTRACT.lean` or `impl/agent-handoff/` before `vm` and `fold` pass.

## What I learned from Lean

- The `bin` case of `compile_correct` without generalizing: what the goal was, which induction hypothesis did not fit, and why `compile_exec` fixed it.
- One more step where you were stuck: what the goal was, what the Infoview or the error said, and what you changed.
- The library facts you used, how you found or checked each one, and why you needed no others. In `refine`, name the array facts behind your helpers and the query that found each one.
