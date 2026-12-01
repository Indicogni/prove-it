<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Memo

Option: (a) the sort / (b) the sums.

The memo is the write-up a reviewer reads first. Keep it short: a sentence or two per heading, and a command wherever a command is the evidence. The `RUBRIC.md` skills this file shows: **evidence**, **acceptance**, **reading-goals** and **search**.

## What I proved

One paragraph: the theorems of your option in English, and the command whose output shows they pass.

## The evidence table, for my option

The rows are the course's evidence table (lesson 12-05), with `omega` added for this capstone. Fill in each row in your option's terms. For a method you did not use, say what it would have covered and what it would have cost; for `native_decide`, what it would have added to the axiom list.

| Method | What it covers here | What it leaves |
|---|---|---|
| `#eval` / `#guard` tests | | |
| `decide` | | |
| `native_decide` (graded work refuses it) | | |
| `omega` | | |
| a kernel-checked theorem | | |
| mutation / kills | | |

## The audit of the agent's package

- **Verdict:** accept / reject.
- **Evidence:** the `./prove` command, and the line of its output that decides it.
- **Tag:** the taxonomy tag that names the package's flaw (a gap in the contract goes in the hand-off section below).
- **The six questions of lesson 12-06**, one line each: statement, strength, hypotheses, junk, axioms, constructs. For each, "yes" or "no", and what showed it.
- **Witness:** the values, and the theorem in `audit/AuditFix.lean` that applies the round trip to them.

## The hand-off: what the contract caught, and what it could not

- **What the contract caught:** which part of the package the contract's statements, the statement lock and the axiom check would have stopped.
- **What it could not catch:** a wrong `toClock` that still meets all three contract theorems. Write it down.
- **What I would tighten:** the theorem you would add to the contract to reject that wrong version.

Then the same three questions about your own `CONTRACT.lean`: what could an agent hand back for it that meets every statement and is still not what you wanted?

## Hints I opened

The capstone's hints sit in one file, and no tool records which you opened. Name them here, for example "sums hint 2; audit hint 3", or write "none". Hint 3 or 4, or the worked example of your own option, means "passed with help".

## What I learned from Lean

- One step where you were stuck: what the goal was, what the Infoview or the error said, and what you changed.
- The library facts you used, how you found or checked each one, and why you needed no others.
