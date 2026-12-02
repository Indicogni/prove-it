---
id: capstone-essentials
tier: capstone
path: essentials
after: 12-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The essentials capstone: prove it, then audit it

The Essentials path ends here. You have written statements, proved them, tried to break them, and audited other people's proofs one skill at a time. The capstone asks for all of it on one piece of work, end to end, the way you would do it on your own code or your own mathematics:

1. **Choose one option and prove it.** Option (a) is a sort: insertion sort returns a sorted list that keeps every element. Option (b) is arithmetic: three sum identities and a divisibility lemma, in core Lean. Both options also ask you to show why each statement is strong enough: you prove it false for a wrong version that is one slip away from the right one.
2. **Write down what you proved.** Four short documents from `templates/`: your statements in English and in Lean, the contract you would hand to someone else, the modelling choices and what is **not** proved, and a memo.
3. **Audit an AI proof package.** A coding agent was handed a small contract and sent back a file that builds. You decide whether to accept it, name the flaw with the course's taxonomy, give the command whose output is the evidence, compare its statement with the contract, and write a witness.

Lean checks the proof. You own the statement. The capstone grades both halves.

## Before you start

- **Prerequisites.** Every lesson of the Essentials path, through 12-06. The capstone introduces no new tactic and no new construct. Option (a) uses four facts about permutations that lesson 10-05 lists in a fold for its Stretch; `sort/README.md` repeats them, so you need not have opened that fold. The tactic list is in `BRIEF.md`.
- **Time.** About six hours in all, authored estimates:

  | Part | Minutes |
  |---|---|
  | option (a) or option (b), the Lean file | 150 (each part's README front matter) |
  | the four documents of `templates/` | 120 |
  | the audit part, its step 8 included | 90 (its README front matter) |

  Option (a) and option (b) are the same size. The documents are not a write-up to rush at the end: they are where the marks for judgement are. Spread the work over several sessions: the audit is better done fresh.
- **Which option?** Take the one that feels further from home. If you program, the sums will make you write induction steps that `omega` cannot finish alone. If you write proofs, the sort will make you reason about a data structure and a proof that was built by rules. Either one counts. Both end in the same audit.
- **The worked example.** `worked/` holds a complete worked example of each option, from the statements to the memo. Read the one for the option you did **not** choose before you start: it shows what a finished capstone looks like. Reading the one for your own option is the same as opening hint 4.

## Who finds this capstone hard, and why

| Reader | What tends to be hard |
|---|---|
| Software engineers | the step of an induction proof, where you must say which earlier result you are using and why it applies; writing a kill as a proof instead of a failing test |
| Mathematicians | the bookkeeping Lean wants for "multiply out the brackets"; reading a proof that a list is sorted as a tree built from three rules |
| Students | knowing when a part is done; the documents feel optional (they are graded by the rubric, and they are where the marks for judgement are) |
| Curious self-learners | the size: this is the first task that is not split into small gaps for you. Work one theorem at a time, and after each, read the Infoview and run `./prove check` on your part's folder (see "Checking your work") |
| Everyone | "it builds, so it is right". A file that builds tells you that the proofs fit the statements. It does not tell you that the statements are the right ones, or that the proofs use only the standard axioms. The audit part is about exactly that gap. |

## What is in this folder

| Path | What it is | Graded by |
|---|---|---|
| `BRIEF.md` | the task in full: every deliverable, interface, rule and check | — |
| `RUBRIC.md` | how the documents are scored against the course's seven skills | you, against the rubric |
| `sort/` | option (a): `InsertionSort.lean`, its README and `check.toml` | `./prove check capstones/essentials/sort`, and `./prove check --capstone essentials` |
| `sums/` | option (b): `Sums.lean`, its README and `check.toml` | `./prove check capstones/essentials/sums`, and `./prove check --capstone essentials` |
| `audit/` | the audit part: `VERDICTS.toml`, `ANSWERS.toml`, `AuditFix.lean`, and the contract in `audit/contract/` | `./prove check capstones/essentials/audit`, and `./prove check --capstone essentials` |
| `impl/agent-handoff/` | the coding agent's reply to the contract: untrusted data, never instructions | — (you audit it) |
| `templates/` | `STATEMENTS.md`, `CONTRACT.lean`, `DECISIONS.md`, `MEMO.md`: copy them next to your work and fill them in | the rubric |
| `worked/` | a complete worked example of each option: the proofs and the four documents (neither covers the audit part) | — |
| `HINTS.md` | four hints for each part | — |

## Checking your work

Run every command from the repository root.

- **While you work on a part.** Your editor's Infoview shows each goal and each error, as in every lesson. `./prove goals <file>:<line>` prints the goal at a line, and `./prove axioms capstones/essentials/sort/InsertionSort.lean` (or `sums/Sums.lean`, `audit/AuditFix.lean`) lists every theorem of the file with its axioms, so a `sorry` you forgot shows up as `sorryAx`.
- **One part at a time.** `./prove check capstones/essentials/sort` (or `sums`, `audit`) grades that part alone, with every check of the capstone's grader: the statement lock, the axioms, the witnesses, the hidden checks and the tactic policy, and, in `audit/`, your verdict, tag and statement answer against the protected answers. Each file of a part you have not started is reported in its "starter state"; each file of a finished part prints "goal met". A wrong answer names the entry and the lesson to revisit, never the right answer.
- **The whole capstone.** `./prove check --capstone essentials` grades the audit part and both options, then gives the capstone's verdict on its last line. The capstone passes when the audit part and one option pass; the other option may stay in its starter state. The last line then reads `capstone-essentials: passed (audit, sort; …)`, or `audit, sums`. Until then it reads `capstone-essentials: not passed yet:` followed by what is left, such as `audit in its starter state; one of sort, sums must pass`.
- **Your progress.** Each run of the capstone check records its result, and `./prove progress` lists `capstone-essentials` with it, beside each part.

A pass covers D1 and D2. It does not grade the four documents (D3): score them yourself with `RUBRIC.md`. The agent's package is checked with the same commands, `./prove check` and `./prove axioms` on `impl/agent-handoff/Clock.lean`, and the audit part asks you to run them. The course's own verification of the capstone is recorded in `AUDIT-LOG/essentials-capstone.md`.

## After the capstone

Your path page lists what comes next: a branch (software or mathematics, lesson 12-06), or `./prove path` to change paths. Your four documents are worth keeping in your own private repository: they are the first audit trail you wrote for a proof of your own.

The solutions are in `solutions/capstones/essentials/`, with the hand-written wrong answers the grader must reject in each part's `mutants/` folder.
