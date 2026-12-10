<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Memo

The memo is the write-up a reviewer reads first. Keep it short: a sentence or two per heading, and a command wherever a command is the evidence. The `RUBRIC.md` skills this file shows: **evidence**, **acceptance**, **reading-goals** and **search**.

## What I built

One paragraph: what `#audit` reports and how, the attribute and why it has a module of its own, and the command whose output shows that both parts pass.

## The evidence table, for this capstone

The rows are every row of the course's evidence table (lesson 12-05), then one row for each check of your tool and for the other tools of the hand-off. Three of the course's rows, `bv_decide`, differential testing and `lake comparator`, are in 12-05's fold "Met later in the software branch"; read that fold if you skipped it. Fill in each row in this capstone's terms. For a method you did not use, say what it would have covered. For each check of your tool, say also whether a finding is a proof, a strong hint or nothing at all, and what the absence of a finding says.

| Method | What it covers here | What it leaves |
|---|---|---|
| `#eval` / `#guard` tests (your bench theorems, the course's test files) | | |
| `decide` (not used here: say what it would cover) | | |
| `native_decide` (graded work refuses it: say what your tool reports on a proof by it) | | |
| `bv_decide` (not used here: say what it would cover) | | |
| a kernel-checked theorem (`WindowFix.lean`) | | |
| mutation / kills (the wrong tools the grader refuses) | | |
| differential testing against a Lean model (not used here: say what it would cover) | | |
| `lake comparator` (not run here: say what it would cover) | | |
| `#audit`: axioms outside the allow-list | | |
| `#audit`: unused hypotheses | | |
| `#audit`: vacuity, "the hypotheses contradict each other" | | |
| `#audit`: vacuity, "no contradiction found" or "gave up" | | |
| `#audit`: `@[audited]` and its error | | |
| `./prove axioms` | | |
| Lean's unused-variables linter | | |
| `./prove ai-check` without `--against` | | |
| `./prove ai-check --against` your contract | | |
| a witness (a theorem that applies the statement) | | |

## The hand-off

- **Verdict:** accept / reject.
- **Evidence:** the `./prove` command, run against your contract, and the lines of its output that decide it.
- **What my `#audit` found first:** the reports that told you where to look, and what each tool of step 3 said about the same theorems.
- **Tag:** the taxonomy tag for the reply's flaw, and why that tag and not `statement-weakened`, which also fits.
- **The hypotheses the linter missed:** the two unused hypotheses your tool reports on the reply, how each one stays out of the linter's warnings, and why your tool still sees them.

## My contract: what my audit changed

- **What the draft asked for that no proof needed:** the hypothesis, and what the draft therefore failed to promise.
- **What my contract changes:** the statement, before and after.
- **What every tool here would still pass:** one reply the agent could send that is clean to `#audit`, meets your contract under `ai-check --against`, and is still not what the team wants. Then the statement you would add, or why no statement can say it.

## Hints I opened

Name the hints you opened, for example "tool hint 2; handoff hint 1", or write "none". Hint 3 or 4, or a look at the course's test files, means "passed with help".

## What I learned from Lean

- One step where you were stuck: what you expected, what Lean printed (a term, an error, a report), and what you changed.
- The Lean functions your tool uses that the lessons did not show, how you found each one, and one you tried and dropped.
