---
id: 00-05-ex1
tier: warm-up
minutes: 5
lesson: 00-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Your workbench

Your first file in the editor. `Workbench.lean` supplies `isPrime` and `euler` (Euler's polynomial n² + n + 41, from lesson 00-01) and one `#eval` line, which asks Lean to compute a number and show it. You read that number in the Infoview, the editor's panel that shows what Lean says about the line under your cursor, and type it into the gap. You write no proof.

`./prove` needs the workbench that lesson 00-05 sets up. Until yours is ready, the browser version on the lesson page shows the same `#eval` result in the playground's Infoview, but only `./prove` grades.

1. From the repository root, run `./prove doctor`. If a line names a problem, fix it first (`START.md`, "If something goes wrong").
2. Open the file in your editor with the Infoview visible.
3. Put the cursor at the end of the `#eval` line and read the number the Infoview shows. Do not change that line.
4. In the file, replace each `sorry` inside a GAP with your answer, and delete the `-- GAP` marker at the end of that line. Leave the lines that start with `-- >>>` and `-- <<<` as they are. Here there is one GAP, in `infoviewAnswer`, and the answer is that number, a natural number (0, 1, 2, …).
5. Run `./prove check 00-05-ex1`.
6. Try `./prove hint 00-05-ex1` to see how hints are printed and recorded. Hint 1 only restates the task; opening it does not mark the item "passed with help".

The hidden check evaluates the `#eval` expression again and compares the result with `infoviewAnswer`. If they differ, `./prove` says a hidden check failed and prints the expression it evaluated.

The file is `chapters/00-the-claim-that-held/exercises/05-ex1-your-workbench/Workbench.lean`.

Done when: `./prove check 00-05-ex1` prints "goal met: pass".
