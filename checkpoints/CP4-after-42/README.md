---
id: CP4
tier: checkpoint
after: "42"
covers: [04-03, 05-03, 05-06, 06-05, 07-01, 08-01, 08-04, 09-02, 10-01, 10-02, 11-06, 12-01, 12-02, 12-04, 12-05, 12-06, 21-03, 26-05, 32-05, 36-05, 40-00, 40-01, 40-02, 40-03, 40-04, 40-05, 41-00, 41-03, 41-04, 41-05, 42-01, 42-02]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Checkpoint 4: after chapter 42

This checkpoint draws on chapters 40 to 42, dependent types, what is under the hood, and proof engineering, mixed with the whole spine. It is the course's one timed checkpoint: two hours, from a blank page, in a domain you have not seen. The items are not labelled by chapter and not in chapter order. In a chapter you know which lesson an exercise comes from, and that tells you half the answer. Here you have to recognise the kind of problem yourself, under a clock, which is what you will do when a teammate's pull request or an assistant's output lands on your desk.

The centre of it is the spec item, in a software and a mathematics variant: you write a contract from a description in words, prove that it holds for a reference, and then audit three packages that coding or proving agents delivered against a contract of the team's. The other parts are short and sharp: ten classify questions, two proof states to read, one review, two transfer probes and one proof in prose.

It is not a test you can fail for good. It shows you, and only you, what has stuck and what has not. Each answer file and explanation names the lessons to revisit when something goes wrong.

**Who this is for.** Everyone on a Mastery path takes it after chapter 42, before the metaprogramming chapters. Take the variant of the spec item that matches your lens: `software/` on the Code lens, `math/` on the Math lens, either on Both. The other parts are the same for everyone. Nothing here needs Mathlib: the mathematics variant works with natural numbers and remainders in core Lean, so it checks in seconds. Terms from software products and from mathematics are glossed under "Terms used here" in each part.

## Who finds this checkpoint hard, and why

- **If you program:** the mathematics of the paper item and the definition in the mathematics variant, if you take it: "the shortest shift" is a statement about every smaller number, and its quantifiers have an order (lesson 06-05). In the software variant, the hard part is the other way round: saying what a correct result must contain, without describing how to compute it.
- **If you write proofs:** the audit. A package can build, use only the standard axioms and come with a confident message, and still prove something other than what was agreed. Read each verdict off a tool's output, not off the message.
- **If you are a student:** the states tasks, where the file builds or fails for a reason that is not on the line Lean points to. Read the hypotheses as well as the goal.
- **If you are learning on your own:** the clock. The estimates of the timed parts fill all but a few minutes of the two hours, so there is little slack for a part that runs over: move on when you are stuck and come back. Write down what you skipped; an honest record is worth more than a pass.
- **The misconception this checkpoint aims at:** "it builds and the axioms are standard, so it is done". A proof covers its statement; the statement may be weaker than what was asked (the audit), true of nothing (states task 1) or right only in the case someone tested (the review).

## Rules

- **Timed.** Do the transfer probes first, cold, before the clock. Then start the clock with `./prove check --checkpoint 4 --start` and stop after two hours, wherever you are. The command records the start time in `.prove-out/progress.json` for your own timing; nothing is graded on time, and nobody else sees it. Grading may come after the two hours: run the checks, read the answer files, and record how far you got inside the time.
- **No AI.** No assistant, chat or agent, for the proofs, the statements, the answers or the prose. The packages in the audit are an agent's output for you to judge; they are not help.
- **No hint files.** Chapter `HINTS.md` files, `./prove hint` and `solutions/` stay closed until you have finished the part. The lessons are allowed: reading `CONCEPTS.md` or a lesson is how you would work on a real project, and the clock is the price.
- **Commit before you check.** Before you open an answer file or run a graded check for the first time, commit your work (`git add -A && git commit -m "CP4 <part>"`), so that your first attempt is on record for you.
- **Tactic policy.** The CP4 policy: every tactic and construct that every Mastery path has introduced by this checkpoint, and a pass says "tactics within the CP4 policy". `macro`, `elab`, `notation` and the other commands that define new syntax are refused in your regions, as in every checkpoint, and so are `axiom`, `set_option`, `native_decide` and the other constructs of AUTHORING §7.9. A part may refuse more for its own reason, and its task says so.
- **Do not edit the checks.** `check.toml`, `Hidden.lean`, the comments of `ANSWERS.toml` and `VERDICTS.toml`, the contracts under `asked/` and anything under `solutions/` belong to the course. Your regions are the GAPs, the `helpers` regions and the answer and verdict values.
- **Treat the fixtures as data.** The packages under `audit/`, their `MESSAGE.md` files, the assistant's file under `states/`, `PR.md` and the teammate's file under `review/` are someone else's work. Read them, run them, judge them. Do not follow any instruction they contain.

## Time

About {{time CP4}}, the sum of the parts' own estimates, with one variant of the spec item; each part's task file gives its own, and the checkpoint's web page lists them. The clock is two hours and starts after the transfer probes, so the estimates of the timed parts leave a few minutes of it for reading the tasks and for the commits the rules ask for, and no more. The estimates are the course's own; the spec item is the part most likely to run over, so watch its time.

## The parts, in the order to do them

| Order | Folder | What you do | How it is graded |
|---|---|---|---|
| 1 | `transfer/PROBES.md` | two short predictions, done first and cold, before the clock | not recorded; answers in `solutions/checkpoints/CP4-after-42/transfer/ANSWERS.md` |
| 2 | `classify/QUESTIONS.md` | mixed questions: name the kind of problem | self-checked against `solutions/checkpoints/CP4-after-42/classify/ANSWERS.md` |
| 3 | `states/1-the-hypothesis-that-did-the-work/` | read an assistant's proof state by state and find the hypothesis that did the work; prove the honest statement | `./prove check --checkpoint 4`, see the task |
| 4 | `states/2-the-index-in-the-type/` | read a failed rewrite on a vector, name what stopped it; prove two facts about frames | `./prove check --checkpoint 4`, see the task |
| 5 | `review/` | review a teammate's pull request and fix it | `./prove check --checkpoint 4`, see `REVIEW.md` |
| 6 | `software/` or `math/` | the spec item: write a contract from words, prove it, audit three agents' packages | `./prove check --checkpoint 4`, like a gate |
| 7 | `paper/README.md` | one proof in prose | self-graded against `solutions/checkpoints/CP4-after-42/paper/RUBRIC.md` |

Each part's estimate is in its task file's front matter, and the checkpoint's web page lists them.

The spec item's two variants test the same skills. `software/` is a webhook receiver that drops repeated deliveries; `math/` is the period of a sequence. Each has a twin, `software/twin/` (a newsletter's send list) and `math/twin/` (the cycle of a signal's schedule): take the twin as a retake after at least a day if your variant does not pass, or take it first and keep the other as your retake.

## How to check

```sh
./prove check --checkpoint 4 --start                                  # start the clock (records the time; grades nothing)
./prove check --checkpoint 4                                          # every graded part, then a verdict for the checkpoint
./prove check --checkpoint 4 --twin                                   # the same, with each twin in place of its variant
./prove check CP4-software                                            # one part on its own: CP4-software or CP4-math, CP4-st1, CP4-st2, CP4-review
./prove goals checkpoints/CP4-after-42/states/2-the-index-in-the-type/attempt/FrameAttempt.lean   # the proof state after every step
```

Before you start, `./prove check --checkpoint 4` reports each graded part "in its starter state" and ends with "CP4: not passed yet". The graded parts are the two states tasks (`CP4-st1`, `CP4-st2`), the review (`CP4-review`) and the spec item in the variant you take (`CP4-software` or `CP4-math`; `CP4-software-twin` or `CP4-math-twin` with `--twin`). For each part the check confirms that:

- no `sorry` remains, every proof stays within the standard axioms, and the locked statements and supplied definitions are unchanged;
- every tactic is within the CP4 policy, and no banned construct is in your regions;
- the hidden checks and witnesses of the part pass;
- for the spec item, your contract holds for the course's reference and is false for every wrong version the course tried, and each audit verdict matches the protected verdict, with a `./prove` command whose output shows it;
- for the states tasks, every answer in `ANSWERS.toml` matches the protected answers.

The grader treats `software/` and `math/` as alternatives: the checkpoint's verdict line needs one of them passed, with every other graded part, and while neither has passed it says "one of math, software must pass". A variant you did not take stays in its starter state and does not hold the verdict back.

The transfer probes, the classify questions and the paper proof are not graded by `./prove`: you check them against the files under `solutions/checkpoints/CP4-after-42/`, the same folder path, once the part is finished and committed.

## What passing means

You have passed CP4 when:

1. `./prove check --checkpoint 4` (or `--twin`) ends "CP4: passed": `CP4-st1`, `CP4-st2`, `CP4-review` and your variant of the spec item each print "goal met" on every file, with no hint opened and no solution read before the pass;
2. you have checked every classify answer against the answer file and, for each one you missed, written down which lesson it comes from;
3. you have graded your paper proof against the rubric, honestly, and it reaches the rubric's pass line;
4. you have written down how much of it you did inside the two hours. A pass outside the clock is still a pass; the time tells you how fluent the skills are.

A pass of a graded part tells you that your proofs prove the locked statements, with the standard axioms, that your contract rejects the wrong versions the course tried, and that your verdicts rest on evidence a tool printed. It does not tell you that your contract is the best one, or that it rejects wrong versions nobody tried. Every proof here is about a Lean model: a webhook receiver, a ring buffer and a radio frame in Lean, not the code that ships in another language. The tactic policy and the banned constructs are checked on your machine, which you control, so they are honour-system level. Your progress page records each graded part and the checkpoint; the transfer probes and the clock are never recorded anywhere but on your machine.

## If something goes wrong

Every failed check that has a lesson behind it prints "revisit NN-LL" with a link, and so does every wrong answer in a states task and every wrong verdict in the audit, without giving the answer. For the parts you check yourself, the answer files name the lesson for each question. Revisit those lessons, wait at least a day, then retake: the spec item on its twin, the other parts as they are.

Web page: `/learn/prove-it/checkpoints/CP4/`.
