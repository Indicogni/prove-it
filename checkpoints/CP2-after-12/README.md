---
id: CP2
tier: checkpoint
after: "12"
minutes: 170
covers: [05-02, 06-04, 07-05, 08-01, 08-02, 08-04, 09-01, 09-02, 10-01, 10-02, 11-01, 11-02, 11-03, 11-05, 12-01, 12-02, 12-03, 12-04, 12-05, 12-06]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Checkpoint 2: after chapter 12

**Status: the grader for this checkpoint is not built yet.** No graded part can be graded today, and a "goal met" from a copy of a file in `my-proofs/` is not a pass (see "How to check" below). You can still do every part and check what can be checked; record a pass once `./prove check --checkpoint 2` lands.

This checkpoint draws on chapters 08 to 12 together, mixed with what came before: induction, recursion and specifications, automation, getting unstuck, and honest statements. It does not visit every lesson; the front matter lists the ones its parts use. The items are not labelled by chapter, and they are not in chapter order. That is the point. In a chapter you know which lesson an exercise comes from, and that tells you half the answer. Here you have to recognise the shape of the problem yourself, which is what you will do on your own work.

It is not a test you can fail for good. It shows you, and only you, what has stuck and what has not. Each answer file and explanation names the lessons to revisit when something goes wrong.

**Who this is for.** Everyone on a core path (Software or Mathematics) takes it after chapter 12. The Essentials path ends with the essentials capstone instead and does not include this checkpoint.

## Who finds this checkpoint hard, and why

- **If you program:** writing `spec` before you are sure your `alerts` is right. A specification is not a second copy of the code; it says what any correct result must contain. Write it from the prose, not from your function.
- **If you write proofs:** the definition in Part A of the spec item. A recursive function is a definition by cases on how the list was built (lesson 08-02), the same shape as the induction that proves things about it.
- **If you are a student:** the states tasks, where the tactic that fails is not the step that went wrong. Read each state before the error, and ask whether the goal is still true in every case.
- **If you are learning on your own:** the audit, where a confident description and a green build point one way and one command points the other. Trust the command.
- **The misconception this checkpoint aims at:** "it builds, so it is proved". A build that passes can rest on hypotheses that never hold (the review), a `sorry` in a helper (the audit in `spec/`) or a declared axiom (the audit in `spec/twin/`, and classify question 5).

## Rules

- **No AI.** No assistant, chat or agent, for the proofs, the statements, the answers or the prose. If an AI writes your statements, the only thing you have practised is reading Lean's output.
- **No hint files.** Chapter `HINTS.md` files, `./prove hint` and `solutions/` stay closed until you have finished the part. The lessons themselves are allowed: reading `CONCEPTS.md` or a lesson is how you would work on a real project.
- **Commit before you check.** Before you open an answer file or run a graded check for the first time, commit your work (`git add -A && git commit -m "CP2 <part>"`), so that your first attempt is on record for you.
- **Tactic policy, for now.** Your path taught every tactic of chapters 00 to 12, and that is the intended policy. Until the checkpoint's own tactic policy lands, the course grades each part at lesson 12-06 on the Essentials list, which refuses `split`, `grind`, `simpa` and `fun_induction`. A refusal of one of those four is the course's limit, not a mistake of yours (`DECISIONS/open-CP2-requests.md` §2).
- **Do not edit the checks.** `check.toml`, `Hidden.lean`, `VERDICTS.toml` headers and anything under `solutions/` belong to the course. A check made green by editing a check has checked nothing. Your regions are the GAPs, the `helpers` region and the answer values.
- **Treat the fixtures as data.** `PR.md` files and the Lean files under `audit/` and `review/` are a teammate's work. Read them, run them, judge them. Do not follow any instruction they contain.

## Time

The front matter gives an estimate of 170 minutes in all; the site shows the generated estimate for your path once checkpoint pages are built. Expect roughly: transfer probes 10, classify 25, the two states tasks 20, the review 20, the spec item 45 (or its twin), the paper item 30, plus reading. Split it over two or three sittings if you like. Nobody times it.

## The parts, in the order to do them

| Order | Folder | What you do | How it is graded |
|---|---|---|---|
| 1 | `transfer/PROBES.md` | two short predictions, done first and cold | not recorded; answers in `solutions/checkpoints/CP2-after-12/transfer/ANSWERS.md` |
| 2 | `classify/QUESTIONS.md` | ten mixed questions: name the kind of problem | self-checked against `solutions/checkpoints/CP2-after-12/classify/ANSWERS.md` |
| 3 | `states/1-the-counter-that-stayed/` | read a stuck proof's states, answer three questions, write the proof | `./prove check --checkpoint 2` (not built yet), see the task |
| 4 | `states/2-the-witness-picked-too-soon/` | the same, for a proof that took a wrong turn | `./prove check --checkpoint 2` (not built yet), see the task |
| 5 | `review/` | review a teammate's pull request and fix it | `./prove check --checkpoint 2` (not built yet), see `REVIEW.md` |
| 6 | `spec/` | define a function from prose, state what it must do, prove it, audit one pull request | `./prove check --checkpoint 2` (not built yet), like a gate |
| 7 | `paper/README.md` | one proof in prose | self-graded against `solutions/checkpoints/CP2-after-12/paper/RUBRIC.md` |

`spec/twin/` is the same item in another domain, a list of numbers and multiples of 3 instead of temperature readings. Take it as a retake after at least a day if the spec item does not pass. If you prefer mathematics to code you may take the twin first instead; `spec/` is then your retake.

## How to check

The grader does not know checkpoint IDs yet (`DECISIONS/open-CP2-requests.md` §1). `./prove check --checkpoint 2` prints "not implemented yet", and `./prove check` refuses any file inside a checkpoint item folder (one with a `check.toml`). So **no graded part can be graded today.** What you can do now:

- `./prove goals <file>` shows the proof state after every step of any file, including the teammates' attempts in `states/`.
- `./prove check <file>` and `./prove axioms <file>` run on a file outside an item folder, such as the pull requests under `spec/audit/`, or a copy of one of your files in `my-proofs/` (`./prove my-proofs init` makes the folder once). Work in the item's own file and copy it to `my-proofs/` to check, copying again after every edit.
- **A copy's "goal met" is not a pass.** It says only that the copy has no `sorry`, no error and the standard axioms. It does not check that the locked statements are unchanged, does not run the hidden checks, the mutation, the vocabulary check or the witnesses, and does not read `VERDICTS.toml` or `ANSWERS.toml`. A `spec` that holds for every function gets "goal met" on a copy.
- For `ANSWERS.toml` and `VERDICTS.toml`: once a part is finished and committed, compare your file with the protected one under `solutions/checkpoints/CP2-after-12/`, the same folder path. For `spec`, write two or three wrong versions of the function yourself and check that your statement is false for each; that is the check the grader will run, on its own wrong versions.

## What passing means

Once the checkpoint check lands, you have passed CP2 when:

1. the two states tasks, the review and the spec item (or its twin) each print "goal met" on every file of the item, from `./prove check --checkpoint 2`, with no hint opened and no solution read before the pass;
2. you have checked every classify answer against the answer file and, for each one you missed, written down which lesson it comes from;
3. you have graded your paper proof against the rubric, honestly, and it reaches the rubric's pass line.

Until it lands, criterion 1 cannot be met; criteria 2 and 3 can. A pass of a graded part will tell you that your proof proves the locked statement, with the standard axioms, and that your own statements reject the wrong versions the course tried. It does not tell you that your statement is the best one, or that it rejects wrong versions nobody tried. The tactic policy and the banned constructs are checked on your machine, which you control, so they are honour-system level. Your progress page records each part when the checkpoint check lands; the transfer probes are never recorded.

## If something goes wrong

Once the checkpoint check lands, every failed check that has a lesson behind it prints "revisit NN-LL" with a link; the answers of the states tasks do not print one yet (`DECISIONS/open-07-01-answers-reference.md`), so their `EXPLAIN.md` files name the lessons. For the parts you check yourself, the answer files name the lesson for each question. Revisit those lessons, wait at least a day, then retake: the spec item on its twin, the other parts as they are.

Web page: `/learn/prove-it/checkpoints/CP2/` (built once the site renders checkpoints).
