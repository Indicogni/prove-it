<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-02 Allow test lines outside the GAPs (engine)

Status: open, not blocking. Owner: engine. Recorded 2026-12-01 by the chapter 02 fixer, round 1.

## Evidence

The overlay rule (AUTHORING §7.6) refuses any edit outside the GAP regions. Learners naturally add a line such as `#eval v + w`, `#eval parseLine "=80"` or `example : decode 2 = some Phase.expired := rfl` to try their answer, and `./prove check` then refuses the file for an edit outside a GAP. Round 1 found three different instructions about this in chapter 02 (starters said "add it above `end …` in the browser version"; one README said "in your editor … delete it before the check"; the AI item said "in your editor"), and the engine refuses all of them in the learner's own copy.

## What the chapter does now

One rule, stated once in the chapter README and in the same words in the starters (02-02-ex2, 02-05-ex1, 02-05-ex2, 02-06-ex1, 02-06-ex2, 02-06-ex2m), the exercise READMEs (02-02-ex2, 02-03-ex3, 02-05-ex1, 02-05-ex2), the review and the AI item: try lines in the playground or in a scratch copy of the file, and delete every line added outside the GAPs before `./prove check`.

## Request

Accept added lines outside the GAPs when each added command is `#eval`, `#guard`, `#check`, `#print` or an anonymous `example`, and none of them changes a declaration of the file. Grade the file with those lines removed (or ignore their output). Then the rule can become "add test lines anywhere".
