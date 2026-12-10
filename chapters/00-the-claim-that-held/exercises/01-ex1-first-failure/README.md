---
id: 00-01-ex1
tier: warm-up
minutes: 5
lesson: 00-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# First failure of a second polynomial

The polynomial 2n² + 29 gives a prime at n = 0, 1, 2 and for a long run after that, like Euler's n² + n + 41. Find the first input where it does not. You write one number, a natural number (0, 1, 2, …), and no proof.

1. Predict first, with the question from lesson 00-01: which input makes every part of 2n² + 29 a multiple of the same number?
2. The argument gives a failing input; to know it is the first, every smaller input must give a prime. Confirm both in the browser version (the link on the exercise card). The file's comments show two lines to add: `#eval isPrime (secondPoly 5)` tries one input, and the line from the chapter's hook, with your own bound, tries every input below it at once. Add such lines only in the browser version, not in your copy of `FirstFailure.lean`: there `./prove check` refuses any edit outside the GAP, and an `#eval` line is one.
   On your workbench (lesson 00-05), experiment in a file of your own instead. Make a file at the repository root whose name starts with `Scratch`, such as `Scratch.lean`; git ignores files with that name, so they never mix with the course or your answers. Copy the two definitions `isPrime` and `secondPoly` into it, add your `#eval` lines below them, and open the file in your editor: the Infoview shows each value beside its line. Keep the file or delete it, as you like; `./prove check` never reads it.
3. In the file, replace each `sorry` inside a GAP with your answer, and delete the `-- GAP` marker at the end of that line. Leave the lines that start with `-- >>>` and `-- <<<` as they are.
4. Once your workbench is set up (lesson 00-05), run the check below. Until then, the browser version is the way in.

The hidden check evaluates two things: `isPrime (secondPoly n)` is `false` at your n, and it is `true` at every smaller n.

Repo path: `chapters/00-the-claim-that-held/exercises/01-ex1-first-failure/FirstFailure.lean`

Done when: `./prove check 00-01-ex1` prints "goal met: pass".
