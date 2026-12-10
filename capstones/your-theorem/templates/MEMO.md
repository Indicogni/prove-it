<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Memo

Claim: one sentence.

The memo is the write-up a reviewer reads first: a teammate, a coauthor, or you in a year. Keep it short: a sentence or two per heading, and a command wherever a command is the evidence. The `RUBRIC.md` skills this file shows: **evidence**, **acceptance**, **reading-goals** and **search**.

## Where the claim comes from

One or two sentences: the code, the course or the research it comes from (in words you could share; never paste private code or unpublished work here if the project may become public), and why it is worth proving rather than testing.

## What I proved

One paragraph: the result in English, how the blueprint gets there, and the command whose output shows it, with the line that decides it. If the result is partial, say which part.

## The evidence table, for my claim

The rows are the course's evidence table (lesson 12-05), with the capstone's own checks added below. Fill in each row in your claim's terms. For a method you did not use, say what it would have covered and what it would have cost; for one that does not apply, say why.

| Method | What it covers here | What it leaves |
|---|---|---|
| `#eval` / `#guard` tests (your milestone 1 tests) | | |
| `decide` | | |
| `native_decide` (the capstone's rules refuse it in a proved theorem) | | |
| `bv_decide` (the capstone's rules refuse it in a proved theorem: its proof adds an axiom of its own) | | |
| a kernel-checked theorem | | |
| mutation / kills (your kills; `./prove mutate` if it applies) | | |
| differential testing against a Lean model | | |
| `lake comparator` / `lake check` on the exported project (lesson 41-05, if your machine has the sandbox) | | |
| `./prove ai-check --against` your contract | | |
| the export's `lake build` and `./prove doctor --project` | | |

## The contract

- **What it asks for:** the statements an implementer must meet, in one sentence each.
- **What it rejects:** each wrong implementation in `CONTRACT_KILLS.lean` and the statement that rejects it.
- **What it accepts:** the implementation you checked with `./prove ai-check --against`, and the last line of that run.
- **What it could not catch:** an implementation that meets every statement and is still wrong for your purpose, if you can find one; the line you would add to reject it, or why no statement can.

## The hand-off (only if you used an agent)

- **Verdict:** accept / reject.
- **Evidence:** the `./prove` command, and the line of its output that decides it.
- **Statement:** did the reply prove your statements as written (`same`), or something `weaker` or `stronger`?
- **What I would tighten:** the line you would add to the contract after reading the reply.

## Help I used

The hints, lessons, worked examples, people and tools you used, and for which part: "none" is an answer. Name every node an AI assistant proved, and how you checked its statement.

## What I learned from Lean

- One step where you were stuck: what the goal was, what the Infoview or the error said, and what you changed.
- The library facts you used, how you found or checked each one (`exact?`, `apply?`, `#check`, a lesson card), and why you needed no others.
- One thing Lean made you decide that your first statement left open.
