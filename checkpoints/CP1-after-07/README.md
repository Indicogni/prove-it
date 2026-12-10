---
id: CP1
tier: checkpoint
after: "07"
covers: [00-02, 01-00, 01-05, 02-00, 02-01, 03-01, 04-02, 04-03, 04-04, 05-01, 05-02, 05-03, 05-04, 05-05, 05-06, 06-01, 06-03, 06-04, 06-05, 06-06, 07-01, 07-02, 07-05]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Checkpoint 1: statements are types

You have finished chapter 07. This checkpoint asks whether what chapters 00 to 07 taught is still
there when nothing tells you which chapter a question comes from. The parts are mixed on purpose:
a question about quantifier order sits next to one about `rfl`, and the blank-page item needs
both. That mixing is what makes it a test of what you can do, not of what you read last.

**Who this is for.** Everyone on a core path (Software or Mathematics) and on Mathematics express
takes it after chapter 07. The Essentials path does not include it: on Essentials it is optional,
and every graded part uses only lessons that path includes (see "What it covers").

## Rules

- **No AI.** Do not ask an assistant for answers, statements or proofs in this checkpoint (lesson
  00-05). It is for you to find out where you stand; an assistant's answer tells you nothing
  about that. Explaining a Lean message or a concept to yourself from the course is fine.
- **No hint files and no solutions** until a part is finished. The checkpoint has no `HINTS.md`
  on purpose, and the chapters' hints and `solutions/` stay closed while you work.
- **Commit before you check.** Commit your work (`git add`, `git commit`) before each
  `./prove check`, so that you can always see what you changed and go back.
- **Do not edit the checks.** `check.toml`, the statements outside the GAP regions and everything
  under `solutions/` are the contract. A check made green by editing the contract proves nothing.

## Order and time

Work through the parts in this order. The times are estimates, not limits: each is the
`minutes` in that part's front matter.

| Part | Folder | What you do | Minutes | Graded by |
|---|---|---|---|---|
| 1 | `transfer/PROBES.md` | two questions from earlier chapters, answered first | 5 | nobody: not recorded |
| 2 | `classify/QUESTIONS.md` | ten short questions, answered by reading | 20 | you, against the answer key |
| 3 | `states/1-the-fact-used-up-too-soon/` | read a stuck proof's states, answer three questions, write the proof | 10 | `./prove`, see the task |
| 4 | `states/2-the-witness-that-falls-short/` | the same, for a proof whose witness falls short | 10 | `./prove`, see the task |
| 5 | `review/` | a teammate's pull request with one flaw: find it with the tools, fix it, comment | 15 | `./prove`, and your comment by you |
| 6 | `spec/` | blank page: prove or refute four claims, write one definition from prose | 50 | `./prove`, like a gate |
| 7 | `paper/` | two proofs in prose, one in each direction | 20 | you, against the rubric |

About {{time CP1}} in all. You may split it over two sittings, between parts.

## Commands

```sh
./prove check --checkpoint 1                    # the states tasks, the review and the blank page, then a verdict for the checkpoint
./prove check --checkpoint 1 --twin             # the same, with the twin of the blank-page item
./prove check checkpoints/CP1-after-07/review   # one part on its own
./prove check CP1-st1                           # one states task on its own (CP1-st2 for the other)
./prove goals <file>:<line>                     # the goals before and after the step on that line
./prove axioms <file>                           # what each theorem depends on
```

Before you start, `./prove check --checkpoint 1` reports each graded part "in its starter
state" and ends "CP1: not passed yet". The graded parts are the two states tasks (`CP1-st1`,
`CP1-st2`), the review (`CP1-review`) and the blank page (`CP1-spec`, or `CP1-spec-twin` with
`--twin`). It ends "CP1: passed" once each of them prints "goal met" on every file.

## What it covers

Chapters 00 to 07: reading the input a failed proof names (00-02), what a definition computes
(01-05) and the fields of a structure (02-01) (01-00 and 02-00 on the fast lane), `Prop` against
`Bool` (03-01), the proof state and the first goal (04-02), backward and forward moves (04-03,
04-04), every connective (05-01 to 05-06), `∀` and `∃` and their order (06-01, 06-03 to 06-06),
and equality, `rw`, `calc` and `omega` (07-01, 07-02, 07-05). The tactic policy of every graded
part is that of lesson 07-05 on the paths that include this checkpoint (Software, Mathematics and
Mathematics express). Those paths take all of chapters 06 and 07, so the grader also accepts what
lessons 06-02, 07-03 and 07-04 introduce, such as `rw … at`. No graded part needs those three
lessons, which the Essentials path skips, so an Essentials learner can take the checkpoint too.
The front matter lists these lessons; a wrong answer in a states task names the one to revisit.

## Pass criteria

- **Blank page (`spec/`):** `./prove check --checkpoint 1` prints "goal met: pass" for `spec`, or
  `--twin` does on a retake.
- **Review:** the check prints "goal met: pass" for `review`, and your three-sentence comment
  names the flaw, the evidence the tools gave, and how to avoid it.
- **Classify:** at least eight of ten right, each with a reason that matches the answer key.
- **States:** the check prints "goal met" for both files of each task: the answers in
  `ANSWERS.toml` match the protected ones, and the proof in the task's fix file passes.
- **Paper:** every part of the rubric present in both proofs.

The tool-graded parts are checked by the kernel against locked statements; the rest is an honour
system, and only you know whether you peeked. If you miss a part, its answer key names the lesson
to reread, and for the states tasks and the blank page so does the check report. Retake the blank page on the twin after at least a day.
On the math lens you may take the twin first; the primary is then your retake.

## Who finds this checkpoint hard, and why

- **Software engineers:** the paper item. Naming a witness in words, then giving each reason a
  reader can check with no compiler to agree, is a different skill from getting a proof accepted.
- **Mathematicians:** the tactic policy. `omega` is allowed, but the step that names a witness or
  opens a box is yours, and the definitions must be unfolded before arithmetic sees them.
- **Students:** Part B of the blank page: turning a sentence of prose into a definition that the
  fixed theorems accept.
- **Curious self-learners:** the review. The pull request is confident and the build is green;
  deciding whether to believe it is the work.
- **The misconception it targets most:** M18, quantifier order is a matter of style.

Solutions: `solutions/checkpoints/CP1-after-07/`. Open each part's folder only after that part
is finished.
