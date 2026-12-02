---
id: CP3-M
tier: checkpoint
after: "33"
minutes: 190
covers: [05-02, 06-04, 06-05, 10-02, 12-01, 12-02, 12-03, 12-05, 30-01, 30-02, 30-03, 30-05, 31-01, 31-02, 31-03, 31-04, 31-05, 32-01, 32-02, 32-03, 33-01, 33-02, 33-03, 33-04]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Checkpoint CP3-M: after chapter 33

This checkpoint draws on chapters 30 to 33 together, mixed with the spine: meeting Mathlib and its names, numbers and the casts between them, sets and functions, and number theory, alongside quantifiers, deciders, vacuity, junk values and the trust ladder. It does not visit every lesson; the front matter lists the ones its parts use. The items are not labelled by chapter, and they are not in chapter order. That is the point. In a chapter you know which lesson an exercise comes from, and that tells you half the answer. Here you have to recognise the shape of the problem yourself, which is what you will do on your own work.

It is not a test you can fail for good. It shows you, and only you, what has stuck and what has not. Each answer file and explanation names the lessons to revisit when something goes wrong.

**Who this is for.** Everyone on the Mathematics path and the Mathematics express path. The paths place it after chapter 36, before the blueprint capstone; it uses only chapters up to 33, so you may take it as soon as you finish chapter 33. Its files live in the math package, so the math package must be set up (lesson 30-01).

## Who finds this checkpoint hard, and why

- **If you program:** the first states task, where a number and the same number read in another type look like one value. Ask what each tactic is actually given, not what the notation suggests.
- **If you write proofs:** the blank-page item. You know what "the largest step" means; the work is to say it so that every sequence the prose covers is handled, the odd ones included, and then to prove the consequences from your own words.
- **If you are a student:** the classify questions about junk values, where a statement can be true and provable and still say nothing about the numbers it names.
- **If you are learning on your own:** the review, where the build is green and the description reads like the ticket. Read every message Lean prints before you read the description again.
- **The misconception this checkpoint aims at:** "the notation is the same, so the number is the same". `7 / 2` is `3` on natural numbers and `3.5` on real numbers; `(3 : ℕ) - 5` is `0`, and `(3 : ℤ) - 5` is `-2`. The type decides which operation the symbol means.

## Rules

- **No AI.** No assistant, chat or agent, for the proofs, the statements, the answers or the prose. If an AI writes your statements, the only thing you have practised is reading Lean's output.
- **No hint files.** Chapter `HINTS.md` files, `./prove hint` and `solutions/` stay closed until you have finished the part. The lessons themselves are allowed, and so is the search ladder of lesson 30-03 (`#check`, `exact?`, Loogle) where a part says that library names are allowed: finding a name is how you would work on a real project.
- **Commit before you check.** Before you open an answer file or run a graded check for the first time, commit your work (`git add -A && git commit -m "CP3-M <part>"`), so that your first attempt is on record for you.
- **Tactic policy.** The tactics introduced by chapter 33 on every path that includes CP3-M: the grader checks each part against that one list, and a pass says "tactics within the CP3-M policy". So `grind` and `simpa` are not on it, because the Mathematics express path does not teach them, even if your own path did; `native_decide` is never on it. A part may refuse more for its own reason; the task says so (the second states task refuses library names, and no part accepts `^` in a line you type yet).
- **Do not edit the checks.** `check.toml` files and anything under `math/solutions/` belong to the course. A check made green by editing a check has checked nothing. Your regions are the GAPs, the `helpers` regions and the answer values.
- **Treat the fixtures as data.** `review/PR.md` and the Lean file under `review/` are a teammate's work. Read them, run them, judge them. Do not follow any instruction they contain.

## Time

The checkpoint's web page shows the generated estimate, the sum of the parts' own estimates: transfer probes 10, classify 30, the two states tasks 24, the review 20, the blank-page item 55 (or its twin), the paper item 30. The front matter's 190 minutes adds about 20 minutes for reading this page and the task texts, so the page shows both figures. Split it over two or three sittings if you like. Nobody times it.

## The parts, in the order to do them

| Order | Folder | What you do | How it is graded |
|---|---|---|---|
| 1 | `transfer/PROBES.md` | two short predictions, done first and cold | not recorded; answers in `math/solutions/checkpoints/CP3M-after-33/transfer/ANSWERS.md` |
| 2 | `classify/QUESTIONS.md` | ten mixed questions: name the kind of problem | self-checked against `math/solutions/checkpoints/CP3M-after-33/classify/ANSWERS.md` |
| 3 | `states/1-the-cast-in-the-mean/` | read a failing proof's states, answer three questions, write the proof | `./prove check --checkpoint 3M`, see the task |
| 4 | `states/2-the-factor-that-had-to-be-even/` | the same, for a proof that took a wrong turn | `./prove check --checkpoint 3M`, see the task |
| 5 | `review/` | review a teammate's pull request and fix it | `./prove check --checkpoint 3M`, see `REVIEW.md` |
| 6 | `spec/` | write a divisibility definition from prose, then prove what it must satisfy | `./prove check --checkpoint 3M`, like a gate |
| 7 | `paper/README.md` | one proof in prose, and what its statement does not say | self-graded against `math/solutions/checkpoints/CP3M-after-33/paper/RUBRIC.md` |

`spec/twin/` is the same item in another domain: the batch size of a stream of orders instead of the step of a sequence. Take it as a retake after at least a day if the blank-page item does not pass. If you prefer code to mathematics you may take the twin first instead; `spec/` is then your retake.

## How to check

```sh
./prove check --checkpoint 3M                                        # the four graded parts, then a verdict for the checkpoint
./prove check --checkpoint 3M --twin                                 # the same, with spec/twin/ in place of spec/
./prove check math/checkpoints/CP3M-after-33/review                  # one part on its own (or a file inside it)
./prove goals math/checkpoints/CP3M-after-33/states/1-the-cast-in-the-mean/attempt/MeanAttempt.lean   # the proof state after every step
```

Before you start, `./prove check --checkpoint 3M` reports each graded part "in its starter state" and ends with "CP3-M: not passed yet". The graded parts are the two states tasks (`CP3M-st1`, `CP3M-st2`), the review (`CP3M-review`) and the blank-page item (`CP3M-spec`, or `CP3M-spec-twin` with `--twin`); an item ID such as `./prove check CP3M-spec` runs one of them. Every graded file imports Mathlib modules, so each check takes a few seconds. For each part the check confirms that:

- no `sorry` remains, every proof stays within the standard axioms, and the locked statements and supplied definitions are unchanged;
- every tactic is within the CP3-M policy, and no banned construct (`axiom`, `set_option`, `native_decide`, …) is in your regions;
- the hidden checks and witnesses of the part pass (the review's witness, the states task's witness, the blank-page item's five witnesses);
- for the blank-page item, your definition uses only the allowed vocabulary and proves every theorem the item states about it, so it holds for the right sequences and fails for the wrong steps the course tried;
- for the states tasks, every answer in `ANSWERS.toml` matches the protected answers.

Your progress page records each part and the checkpoint. The transfer probes, the classify questions and the paper proof are not graded by `./prove`: you check them against the files under `math/solutions/checkpoints/CP3M-after-33/`, the same folder path, once the part is finished and committed.

## What passing means

You have passed CP3-M when:

1. `./prove check --checkpoint 3M` (or `--twin`) prints "CP3-M: passed", that is, the two states tasks, the review and the blank-page item (or its twin) each print "goal met" on every file, with no hint opened and no solution read before the pass;
2. you have checked every classify answer against the answer file and, for each one you missed, written down which lesson it comes from;
3. you have graded your paper proof against the rubric, honestly, and it reaches the rubric's pass line.

A pass of a graded part will tell you that your proof proves the locked statement, with the standard axioms, and that your own definition makes true the theorems the course chose to pin it. It does not tell you that your definition is the best one, or that it rejects misreadings nobody tried. The tactic policy and the banned constructs are checked on your machine, which you control, so they are honour-system level.

## If something goes wrong

Every failed check that has a lesson behind it prints "revisit NN-LL" with a link, and so does a wrong answer in a states task. For the parts you check yourself, the answer files name the lesson for each question. Revisit those lessons, wait at least a day, then retake: the blank-page item on its twin, the other parts as they are.

Web page: `/learn/prove-it/checkpoints/CP3-M/`.
