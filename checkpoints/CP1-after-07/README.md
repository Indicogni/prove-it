---
id: CP1
tier: checkpoint
minutes: 126
after: "07"
covers: ["00", "01", "02", "03", "04", "05", "06", "07"]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Checkpoint 1: statements are types

You have finished chapter 07. This checkpoint asks whether what chapters 00 to 07 taught is still
there when nothing tells you which chapter a question comes from. The parts are mixed on purpose:
a question about quantifier order sits next to one about `rfl`, and the blank-page item needs
both. That mixing is what makes it a test of what you can do, not of what you read last.

> **The grader cannot check this checkpoint in place yet.** `./prove check --checkpoint 1` prints
> "not implemented yet", and `./prove check` on the `review` or `spec` folder prints "nothing to
> check" without grading anything, even though it exits without an error. Until the checkpoint
> check lands, read "How to check today" below: it says what works and how far it goes.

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

Work through the parts in this order. The times are estimates, not limits: each part's
`minutes` in its front matter, except the review's, which has no front matter and is an
estimate of its own.

| Part | Folder | What you do | Minutes | Graded by |
|---|---|---|---|---|
| 1 | `transfer/PROBES.md` | two questions from earlier chapters, answered first | 5 | nobody: not recorded |
| 2 | `classify/QUESTIONS.md` | ten short questions, answered by reading | 20 | you, against the answer key |
| 3 | `states/` | two proof attempts: find the step after which no tactic could finish | 16 | you, against the answer key |
| 4 | `review/` | a teammate's pull request with one flaw: find it with the tools, fix it, comment | 15 | `./prove`, and your comment by you |
| 5 | `spec/` | blank page: prove or refute four claims, write one definition from prose | 50 | `./prove`, like a gate |
| 6 | `paper/` | two proofs in prose, one in each direction | 20 | you, against the rubric |

About two hours in all. You may split it over two sittings, between parts.

## Commands

```sh
./prove check --checkpoint 1                    # not yet: the review, the blank page and the two states files
./prove check --checkpoint 1 --twin             # not yet: the twin of the blank-page item
./prove check checkpoints/CP1-after-07/review   # not yet: one part on its own
./prove goals <file>:<line>                     # works: the goals before and after the step on that line
./prove axioms <file>                           # works: what each theorem depends on
```

## How to check today

The checkpoint check is not in the grader yet (`DECISIONS/open-CP1-engine-requests.md`). Until
it is, these work:

- `./prove goals <file>:<line>` and `./prove axioms <file>` on any file of the checkpoint.
- `./prove check checkpoints/CP1-after-07/states` runs the two teammates' attempts.
- For the review and the blank page, check a copy. `./prove my-proofs init` makes the folder
  `my-proofs/` once; copy the Lean file there (for example `QuotaWindows.lean`) and run
  `./prove check my-proofs/QuotaWindows.lean`. The report lists every warning, `sorry` and
  axiom of the copy. Work in the copy, then put your GAP regions back into the checkpoint file.
  For the blank page the copy always reports the `sorry` of the slots you leave as shipped;
  `./prove axioms my-proofs/Timeouts.lean` shows which theorems still rest on `sorryAx`.

A copy is not graded against the locked statements, the hidden checks or the tactic policy, so
"goal met" on a copy means only that the file elaborates with no `sorry` and within the standard
axioms. The full verdict needs the checkpoint check.

## What it covers

Chapters 00 to 07: reading the input a failed proof names (00-02), what a definition computes
(01-05) and the fields of a structure (02-01), `Prop` against `Bool` (03-01), the proof state and
the first goal (04-02), backward and forward moves (04-03, 04-04), every connective (05-01 to
05-06), `∀` and `∃` and their order (06-01, 06-03 to 06-06), and equality, `rw`, `calc` and
`omega` (07-01, 07-02, 07-05). The tactic policy of every graded part is that of lesson 07-05 on
every path, so lessons 06-02, 07-03 and 07-04, which the Essentials path skips, are not needed.

## Pass criteria

- **Blank page (`spec/`):** `./prove check --checkpoint 1` prints "goal met: pass" for `spec`, or
  `--twin` does on a retake. (Not checkable yet: see "How to check today".)
- **Review:** the check prints "goal met: pass" for `review`, and your three-sentence comment
  names the flaw, the evidence the tools gave, and how to avoid it. (Not checkable yet either.)
- **Classify:** at least eight of ten right, each with a reason that matches the answer key.
- **States:** both steps named, and for each a context in which the hypotheses hold and the goal
  is false.
- **Paper:** every part of the rubric present in both proofs.

The tool-graded parts are checked by the kernel against locked statements; the rest is an honour
system, and only you know whether you peeked. If you miss a part, its answer key names the lesson
to reread, and for the blank page so does the check report. Retake the blank page on the twin after at least a day.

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
