<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Memo

Option: (a) primes that leave remainder 3, or (b) a bounded monotone sequence converges. Delete the one you did not take.

The memo is the write-up a reviewer reads first. Keep it short: a sentence or two per heading, and a command wherever a command is the evidence. The `RUBRIC.md` skills this file shows: **evidence**, **acceptance**, **reading-goals** and **search**.

## What I proved

One paragraph: the result in English, how the blueprint gets there, and the command whose output shows it passes.

## The evidence table, for my option

The rows are the course's evidence table (lesson 12-05), every row of it, with `omega` and the absence check added below for this capstone. Fill in each row in your option's terms. For a method you did not use, say what it would have covered and what it would have cost; for one that does not apply here, say why.

| Method | What it covers here | What it leaves |
|---|---|---|
| `#eval` / `#guard` tests (for example, the primes below 100 that leave remainder 3; in (b), the first terms of a sequence, which real numbers cannot `#eval`) | | |
| `decide` | | |
| `native_decide` (graded work refuses it) | | |
| `bv_decide` | | |
| a kernel-checked theorem | | |
| mutation / kills (here: the statement tests, `without_bound`, …, `hypothesis_needed`) | | |
| differential testing against a Lean model | | |
| `lake comparator` (the course runs it on its reference) | | |
| `omega` | | |
| forbid by absence (the import allow-list) | | |

## The hand-off

- **Verdict:** accept / reject.
- **Evidence:** the `./prove` command, and the line of its output that decides it.
- **Tag:** the taxonomy tag that names the reply's flaw.
- **Statement:** `same`, `weaker` or `stronger`, the answer you wrote while reading, before any tool ran; and whether `ai-check`'s advice line changed it.
- **The six questions of lesson 12-06, and the seventh** ("does the result rest on the plan?"), one line each: "yes" or "no", and what showed it.

## What the contract caught, and what it could not

- **What `./prove ai-check --against` reported** on the reply, with your contract. Paste its last line, and say what its `passed: imports` line checked: the math package's allow-list, or your option's imports in the brief? Which tool holds a file to the brief's imports?
- **What it caught:** which part of the reply your contract's statements, the statement lock and the axiom check stopped, or "nothing".
- **What it could not catch:** what the reply does that your contract does not rule out. Is that a flaw of the reply, of your contract, or of contracts of statements in general?
- **What I would tighten:** the line you would add to the contract, or the check you would ask for outside it, to reject this reply. Say which of the brief's rules a contract of statements can express, and which only the grader's setup can.

## Hints I opened

A hint you read in `HINTS.md` or on the capstone's page is recorded nowhere; `./prove hint` records the level in your local progress. Name every hint you opened here, either way, for example "hint 2", or write "none". Hint 3 or 4, or the course's blueprint stages before you passed, means "passed with help".

## What I learned from Lean

- One step where you were stuck: what the goal was, what the Infoview or the error said, and what you changed. In (a), a good candidate is the moment `omega` failed in node 1 or node 3; in (b), a goal written as a function applied to an argument, which `linarith` or `exact_mod_cast` read as written.
- The library facts you used, how you found or checked each one (`exact?`, `apply?`, `#check`, a lesson card), and why you needed no others.
