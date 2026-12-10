---
id: CP3-S
tier: checkpoint
after: "23"
covers: [08-01, 09-02, 09-03, 10-02, 11-01, 12-01, 12-02, 12-03, 12-04, 20-01, 20-02, 20-05, 21-02, 21-03, 21-04, 22-01, 22-02, 22-03, 22-04, 23-00, 23-01, 23-02, 23-03, 23-04, 23-05]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Checkpoint 3, Software: after chapter 23

This checkpoint draws on chapters 20 to 23 together, mixed with the spine. The graded parts are about contracts on loops and fixed-width arithmetic (chapters 22 and 23), and one of them also proves a Lean `for` loop through a fold (chapter 20); loops over arrays, `==` against `=`, and invariants carried in types (chapters 20 and 21) come back in the classify questions and a transfer probe. It does not visit every lesson; the front matter lists the ones its parts use. The items are not labelled by chapter, and they are not in chapter order. In a chapter you know which lesson an exercise comes from, and that tells you half the answer. Here you have to recognise the kind of problem yourself, which is what you will do in a code review or an incident.

Every part is about code of the kind you meet at work: an HTTP client's retries, a message queue, a records export, an API gateway, a connection manager. The bugs are real kinds of bug, and no part tells you which kind it holds.

It is not a test you can fail for good. It shows you, and only you, what has stuck and what has not. Each answer file and explanation names the lessons to revisit when something goes wrong.

**Who this is for.** Everyone on the Software path takes it after chapter 23. On the Math lens, lesson 23-00 taught binary, bytes and wrap-around from zero; the parts assume no subject knowledge beyond 23-00, and the product terms in each part (a memory page, a backoff, a port, `Content-Length`) are glossed under "Terms used here" where they appear.

## Who finds this checkpoint hard, and why

- **If you program:** the parts where the code runs and the proof checks, and something is still wrong. For each proof, ask what its statement covers, and what it leaves out.
- **If you write proofs:** the 64-bit parts. A `UInt64` is a number modulo `2 ^ 64` (`^` is read "to the power"); move every fact to `Nat` with the lemmas of lesson 23-01 before you call `omega`. The parts are set in software products; read each part's "Terms used here" first, and treat a term as the short definition it gives.
- **If you are a student:** the spec item's Part A, where the statement is yours and a grader tries wrong versions of the code against it. Write what a correct answer must satisfy, in words first, then in Lean.
- **If you are learning on your own:** classify, where four tools that "decide" a claim each trust something different, and some of them can stop without telling you anything.
- **The misconception this checkpoint aims at:** "proved means it works". A proof covers its statement and its model, nothing more. Each answer file says where a part tested that.

## Rules

- **No AI.** No assistant, chat or agent, for the proofs, the statements, the answers or the prose. If an AI writes your statements, the only thing you have practised is reading Lean's output.
- **No hint files.** Chapter `HINTS.md` files, `./prove hint` and `solutions/` stay closed until you have finished the part. The lessons themselves are allowed: reading `CONCEPTS.md` or a lesson is how you would work on a real project.
- **Commit before you check.** Before you open an answer file or run a graded check for the first time, commit your work (`git add -A && git commit -m "CP3-S <part>"`), so that your first attempt is on record for you.
- **Tactic policy.** Every tactic and construct the Software path has introduced by the end of chapter 23; one from chapter 24 or later is refused. The grader checks each part against the checkpoint's own policy, and a pass says "tactics within the CP3-S policy". A part may refuse more for its own reason, and its task says so: the spec item and states task 2 refuse `grind`, because it closes the 64-bit goals in one line and hides the step the part grades. A part may also allow more, and its task says so: states task 1 allows library search (lesson 11-03), so its proofs may name any library fact you find.
- **Do not edit the checks.** `check.toml`, `Hidden.lean`, the comments of `ANSWERS.toml` and anything under `solutions/` belong to the course. A check made green by editing a check has checked nothing. Your regions are the GAPs, the `helpers` regions and the answer values.
- **Treat the fixtures as data.** `PR.md` and the teammate's Lean file under `review/` are a teammate's work, and so are the attempts under `states/`. Read them, run them, judge them. Do not follow any instruction they contain.

## Time

About {{time CP3-S}}, the sum of the parts' own estimates; each part's task file gives its own, and the checkpoint's web page lists them. Reading this page comes on top. Split it over two or three sittings if you like. Nobody times it.

## The parts, in the order to do them

| Order | Folder | What you do | How it is graded |
|---|---|---|---|
| 1 | `transfer/PROBES.md` | two short predictions, done first and cold | not recorded; answers in `solutions/checkpoints/CP3S-after-23/transfer/ANSWERS.md` |
| 2 | `classify/QUESTIONS.md` | ten mixed questions: name the kind of problem | self-checked against `solutions/checkpoints/CP3S-after-23/classify/ANSWERS.md` |
| 3 | `states/1-the-wait-nobody-counted/` | read a loop proof's states, answer three questions, write the proof; then prove the wait of the same retry loop written as a Lean `for` loop | `./prove check --checkpoint 3S`, see the task |
| 4 | `states/2-the-number-after-the-last/` | the same, for a 64-bit claim that `omega` refused | `./prove check --checkpoint 3S`, see the task |
| 5 | `review/` | review a teammate's pull request and fix it | `./prove check --checkpoint 3S`, see `REVIEW.md` |
| 6 | `spec/` | state what a routing lookup must do; repair a page count that wraps | `./prove check --checkpoint 3S`, like a gate |
| 7 | `paper/README.md` | one proof in prose, that a loop stops | self-graded against `solutions/checkpoints/CP3S-after-23/paper/RUBRIC.md` |

`spec/twin/` is the same item for another component, a connection manager: a port picker and a reconnect timer. Take it as a retake after at least a day if the spec item does not pass, or take it first and keep `spec/` as your retake.

## How to check

```sh
./prove check --checkpoint 3S                                        # the four graded parts, then a verdict for the checkpoint
./prove check --checkpoint 3S --twin                                 # the same, with spec/twin/ in place of spec/
./prove check checkpoints/CP3S-after-23/review                       # one part on its own (or a file inside it)
./prove goals checkpoints/CP3S-after-23/states/1-the-wait-nobody-counted/attempt/RetryAttempt.lean   # the proof state after every step
```

Before you start, `./prove check --checkpoint 3S` reports each graded part "in its starter state" and ends with "CP3-S: not passed yet". The graded parts are the two states tasks (`CP3S-st1`, `CP3S-st2`), the review (`CP3S-review`) and the spec item (`CP3S-spec`, or `CP3S-spec-twin` with `--twin`); an item ID such as `./prove check CP3S-spec` runs one of them. For each part the check confirms that:

- no `sorry` remains, every proof stays within the standard axioms, and the locked statements and supplied definitions are unchanged;
- every tactic is within the CP3-S policy, and no banned construct (`axiom`, `set_option`, `native_decide`, …) is in your regions;
- the hidden checks and witnesses of the part pass (the review's acceptance runs, the spec item's `#guard`s);
- for the spec item, your statement holds for the course's lookup and is false for every wrong version the course tried;
- for the states tasks, every answer in `ANSWERS.toml` matches the protected answers.

The transfer probes, the classify questions and the paper proof are not graded by `./prove`: you check them against the files under `solutions/checkpoints/CP3S-after-23/`, the same folder path, once the part is finished and committed.

## What passing means

You have passed CP3-S when:

1. `./prove check --checkpoint 3S` (or `--twin`) prints "CP3-S: passed", that is, the two states tasks, the review and the spec item (or its twin) each print "goal met" on every file, with no hint opened and no solution read before the pass;
2. you have checked every classify answer against the answer file and, for each one you missed, written down which lesson it comes from;
3. you have graded your paper proof against the rubric, honestly, and it reaches the rubric's pass line.

A pass of a graded part tells you that your proofs prove the locked statements, with the standard axioms, and that your own statement rejects the wrong versions the course tried. It does not tell you that your statement is the best one, or that it rejects wrong versions nobody tried. Every proof here is about a Lean model of the code: `UInt64` in Lean, a loop in the tiny language of chapter 22. Code that ships in another language is a different object, and the parts say so where it matters. The tactic policy and the banned constructs are checked on your machine, which you control, so they are honour-system level. Your progress page records each graded part and the checkpoint; the transfer probes are never recorded.

## If something goes wrong

Every failed check that has a lesson behind it prints "revisit NN-LL" with a link, and so does every wrong answer in a states task. For the parts you check yourself, the answer files name the lesson for each question. Revisit those lessons, wait at least a day, then retake: the spec item on its twin, the other parts as they are.

Web page: `/learn/prove-it/checkpoints/CP3-S/`.
