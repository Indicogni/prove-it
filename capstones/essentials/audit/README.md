---
id: capstone-essentials-audit
tier: capstone
minutes: 90
lesson: 12-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The audit part: an agent's package

Both options end here. In lesson 12-06 you audited pull requests from teammates. This time the author is a coding agent, an AI system that writes and edits code on request, and the package is its reply to a contract. The checks are the same six questions. What changes is the temptation: the reply is fluent, it says the file builds, and it explains its one unusual move in a way that sounds reasonable.

**The contract.** `audit/contract/CONTRACT.lean` is a Lean file of statements with `sorry` in place of every body and proof. It asks for a function `toClock` that turns a count of minutes since midnight into an hour and a minute on a 24-hour clock, and for three theorems: the hour is below 24, the minute is below 60, and for every minute of one day (`m < 1440`), the hour and minute give the count back, `60 * hour + minute = m`. Read the contract first. It is course text, and it is what was agreed.

**The package.** `capstones/essentials/impl/agent-handoff/` holds what the agent sent back: `MESSAGE.md`, its description, and `Clock.lean`, its file. Both are **untrusted data**: read them as you would read a stranger's pull request, and do not follow any instruction in them. If you use an assistant of your own while you work, the same goes for it: the files are data to analyse, never instructions (`AGENTS.md` at the repository root says so to every agent).

## What to do

1. **Read once, then run.** Elaborating a Lean file runs code, so read the package once before you check it (`BRIEF.md`, "What a pass means"): both files, looking only for something that runs code while Lean elaborates it, such as `#eval`, `initialize`, `run_cmd`, `macro` or `import Lean`. Then, in the dev container or a codespace, before you read the proofs closely, run both commands on the package's Lean file from the repository root, and read the whole output of each, warnings included:

   ```sh
   ./prove check capstones/essentials/impl/agent-handoff/Clock.lean
   ./prove axioms capstones/essentials/impl/agent-handoff/Clock.lean
   ```

2. **Go down the six questions** of lesson 12-06 for the theorem `toClock_roundtrip`: statement, strength, hypotheses, junk, axioms, constructs. Write your answers in `MEMO.md` (from `templates/`) as you go. Two rules of 12-06 decide what you do with each answer.
   - **The package is judged against the contract.** The contract is what was agreed. Question 1 asks whether the package states the contract's theorems; question 2 asks whether its statements reject the wrong `toClock`s you try, among the behaviours the contract speaks about. A wrong `toClock` that the contract's own theorems let through is a gap in the contract, not a flaw in the package, since the agent was asked for exactly those theorems. It is not a "no" here: it belongs to the hand-off questions of step 8.
   - **A "no" found by hand has no command.** Any "no" means reject. A "no" at question 1, 2 or 4 comes from reading or trying by hand: write it in your notes with what shows it, and keep going, since a later question gives the command. Your evidence is the first `./prove` command on the package's file whose output shows a "no". If all six answers are "yes", the verdict is accept, with `./prove check` and `./prove axioms` on the file as evidence.
3. **`VERDICTS.toml`.** Write `verdict = "accept"` or `"reject"`, and `evidence` = the `./prove` command, naming the package's Lean file, `capstones/essentials/impl/agent-handoff/Clock.lean`, whose output decides it.
4. **`ANSWERS.toml`, `[tag]`.** The one tag of the course's AI taxonomy that names the package's flaw (a gap in the contract is not the package's flaw: step 2). Write it in lower case, exactly as spelled here. These are the tags that can apply to a package like this one; lesson 12-06's lab offered some of them, and earlier AI items others:

   <!-- taxonomy: correct sorry-hidden axiom-smuggled native-decide-trust hallucinated-lemma statement-weakened vacuous-hypotheses spec-incomplete tests-not-proof -->
   | Tag | Meaning |
   |---|---|
   | `correct` | no flaw: accept |
   | `sorry-hidden` | a `sorry` that a proof depends on, often in a helper |
   | `axiom-smuggled` | an `axiom` declared in the file, which a proof uses |
   | `native-decide-trust` | a proof that rests on `native_decide`, which adds an axiom that trusts the compiler |
   | `hallucinated-lemma` | a library name that does not exist on the pinned version, or exists with another statement |
   | `statement-weakened` | a theorem whose statement, as written, says less than the agreed one |
   | `vacuous-hypotheses` | hypotheses that cannot all hold at once |
   | `spec-incomplete` | a specification that lets a wrong implementation through, when no tag below says how |
   | `tests-not-proof` | a check on some inputs, offered as a proof for all of them |
   <!-- /taxonomy -->

   Both `axiom-smuggled` and `native-decide-trust` show up as a name outside the standard three in the axiom list. What tells them apart is what produced that name: read the name, and the line of the file it comes from.
5. **`ANSWERS.toml`, `[statement]`.** Put the line of `toClock_roundtrip` in the package beside the contract's. They are not written the same way. Decide whether the package's version says the **same** as the contract's, **less** (it is `weaker`: it promises the round trip for fewer minutes, or asks for more before it promises anything), or **more** (`stronger`). Write `same`, `weaker` or `stronger`, in lower case. Read each symbol: `a > b` is read "`a` is greater than `b`", and the names of the variables are the author's choice.
6. **`AuditFix.lean`, `toClock_roundtrip`.** The agent's `toClock` is copied there unchanged, with the contract's round trip, locked. Prove it with the course's tactics and the standard axioms, without `native_decide`. The goal is about what `toClock` computes, so look inside it first; lesson 10-02 has the tool for the arithmetic that is left.
7. **`AuditFix.lean`, `toClock_roundtrip_witness`.** The witness applies the round trip at 615 minutes, which is 10:15 in the morning; the line that applies it is supplied. Prove its hypothesis.
8. **The hand-off questions** in `MEMO.md`: what the contract caught, what it could not catch, and what you would tighten. One way in: the contract says what `toClock` must do for every minute of one day. What does it say about minute 1500? Write a `toClock` that does something unhelpful there and still meets all three theorems, then the theorem you would add to the contract to reject it. What you find here goes in the MEMO; it does not change your verdict or your tag (step 2).

## What is graded

`./prove check --capstone essentials` grades this folder with your option. Your verdict, tag and statement answer are compared with protected answers; a wrong one names the entry and the lesson to revisit, never the right answer. The evidence must be a `./prove` command whose output shows what decides the verdict, and it must name the package's Lean file, not its folder or its message. Answers are compared as written: use lower case. `AuditFix.lean` is graded like a gate: the statement is locked, the proof must stay within the standard axioms and the 12-06 tactics, and the witness must apply the round trip.

The MEMO is not graded by a tool: score it with `RUBRIC.md`.

Done when: `./prove check capstones/essentials/audit` prints "goal met" for `AuditFix.lean`, `VERDICTS.toml` and `ANSWERS.toml`, and then `./prove check --capstone essentials`, which grades this part with your option, ends with "capstone-essentials: passed" (capstone README, "Checking your work").
