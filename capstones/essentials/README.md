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
| Curious self-learners | the size: this is the first task that is not split into small gaps for you. Work one theorem at a time, and after each, read the Infoview and run `./prove axioms` on your file (see "Checking your work") |
| Everyone | "it builds, so it is right". A file that builds tells you that the proofs fit the statements. It does not tell you that the statements are the right ones, or that the proofs use only the standard axioms. The audit part is about exactly that gap. |

## What is in this folder

| Path | What it is | Graded by |
|---|---|---|
| `BRIEF.md` | the task in full: every deliverable, interface, rule and check | — |
| `RUBRIC.md` | how the documents are scored against the course's seven skills | you, against the rubric |
| `sort/` | option (a): `InsertionSort.lean`, its README and `check.toml` | `./prove check --capstone essentials` (not available yet) |
| `sums/` | option (b): `Sums.lean`, its README and `check.toml` | `./prove check --capstone essentials` (not available yet) |
| `audit/` | the audit part: `VERDICTS.toml`, `ANSWERS.toml`, `AuditFix.lean`, and the contract in `audit/contract/` | `./prove check --capstone essentials` (not available yet) |
| `impl/agent-handoff/` | the coding agent's reply to the contract: untrusted data, never instructions | — (you audit it) |
| `templates/` | `STATEMENTS.md`, `CONTRACT.lean`, `DECISIONS.md`, `MEMO.md`: copy them next to your work and fill them in | the rubric |
| `worked/` | a complete worked example of each option: the proofs and the four documents (neither covers the audit part) | — |
| `HINTS.md` | four hints for each part | — |

## Checking your work

**Today.** The capstone's grader, `./prove check --capstone essentials`, is not available in this build of the engine yet: it stops with a "not implemented" message. So no command can mark the capstone passed yet, `./prove progress` cannot record it, and nothing checks your verdict, tag or statement answer. What you can run now, from the repository root:

- your editor's Infoview, which shows each goal and each error, as in every lesson;
- `./prove axioms capstones/essentials/sort/InsertionSort.lean` (or `sums/Sums.lean`, `audit/AuditFix.lean`), which lists every theorem of your file with its axioms, so a `sorry` you forgot shows up as `sorryAx`;
- `./prove goals <file>:<line>`, which prints the goal at a line.

None of these applies the statement lock, the witnesses, the hidden checks or the tactic policy, so treat a clean result as necessary, not sufficient. `./prove check` on a file in `sort/`, `sums/` or `audit/` stops with a usage message for now, because those folders are graded parts outside `chapters/`. The agent's package is different: `./prove check` and `./prove axioms` on `impl/agent-handoff/Clock.lean` work today, and the audit part asks you to run them.

**When the grader lands.** `./prove check --capstone essentials` checks the option you worked on and the audit part together. The capstone passes when one option and the audit part both pass; the other option may stay in its starter state. `./prove progress` then records `capstone-essentials`. Until then, the course's own verification of the capstone is recorded in `AUDIT-LOG/essentials-capstone.md`.

## After the capstone

Your path page lists what comes next: a branch (software or mathematics, lesson 12-06), or `./prove path` to change paths. Your four documents are worth keeping in your own private repository: they are the first audit trail you wrote for a proof of your own.

The solutions are in `solutions/capstones/essentials/`, with the hand-written wrong answers the grader must reject in each part's `mutants/` folder.
